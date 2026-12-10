// SPDX-License-Identifier: MPL-2.0
// FlyHand: Illustrator file format plug-in that opens FreeHand 3–11/MX documents.
//
// The FreeHand document is read with libfreehand into a flyhand::Model, written as an
// Illustrator 8 file (FHAIWriter) and opened by Illustrator itself, which then handles missing
// fonts. The only state kept between calls is the timer that opens that file. That route is
// experimental (FLYHAND_AI=1); by default the art is built in the new document through the SDK
// and fonts that are not installed fall back to Illustrator's default font.

#include "SPConfig.h"
#include "SPBasic.h"
#include "SPBlocks.h"
#include "SPInterf.h"
#include "SPAccess.h"
#include "AIArt.h"
#include "AIATEPaint.h"
#include "AIArtboard.h"
#include "AIDocument.h"
#include "AIDocumentList.h"
#include "AIFileFormat.h"
#include "AIFilePath.h"
#include "AIFont.h"
#include "AIGroup.h"
#include "AIPath.h"
#include "AIPathStyle.h"
#include "AIPlaced.h"
#include "AITextFrame.h"
#include "AITimer.h"
#include "AITransformArt.h"
#include "AIUnicodeString.h"
#include "ATETextSuitesImportHelper.h"
#include "IText.h"
#include "IAIArtboards.hpp"
#include "IAIFilePath.hpp"
#include "IAIUnicodeString.h"

#include "FlyHandSuiteVersions.h"

#include <algorithm>
#include <cstdarg>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <ctime>
#include <cctype>
#include <map>
#include <set>
#include <cmath>
#include <string>
#include <vector>

#include <CoreFoundation/CoreFoundation.h>
#include <fts.h>
#include <sys/stat.h>
#include <unistd.h>

#include <libfreehand/libfreehand.h>
#include <librevenge-stream/librevenge-stream.h>

#include "FHAIWriter.h"
#include "FHPainter.h"

#ifndef FLYHAND_VERSION
#define FLYHAND_VERSION "dev"
#endif

extern "C" {
SPBasicSuite *sSPBasic = nullptr;
SPBlocksSuite *sSPBlocks = nullptr;
AIArtSuite *sAIArt = nullptr;
AIArtboardSuite *sAIArtboard = nullptr;
AIDocumentSuite *sAIDocument = nullptr;
AIFileFormatSuite *sAIFileFormat = nullptr;
AIFilePathSuite *sAIFilePath = nullptr;
AIGroupSuite *sAIGroup = nullptr;
AIPathSuite *sAIPath = nullptr;
AIPathStyleSuite *sAIPathStyle = nullptr;
AIUnicodeStringSuite *sAIUnicodeString = nullptr;
AITextFrameSuite *sAITextFrame = nullptr;
AIFontSuite *sAIFont = nullptr;
AIATEPaintSuite *sAIATEPaint = nullptr;
AITransformArtSuite *sAITransformArt = nullptr;
AITimerSuite *sAITimer = nullptr;
AIPlacedSuite *sAIPlaced = nullptr;
AIDocumentListSuite *sAIDocumentList = nullptr;
EXTERN_TEXT_SUITES
}

namespace {

const char *kLogPath = "/tmp/flyhand.log";
const ASErr kFlyHandReadErr = 'FHR!';

void logLine(const char *fmt, ...) __attribute__((format(printf, 1, 2)));
void logLine(const char *fmt, ...) {
  FILE *f = std::fopen(kLogPath, "a");
  if (!f) return;
  char when[32];
  const std::time_t t = std::time(nullptr);
  std::strftime(when, sizeof when, "%Y-%m-%d %H:%M:%S", std::localtime(&t));
  std::fprintf(f, "%s ", when);
  va_list ap;
  va_start(ap, fmt);
  std::vfprintf(f, fmt, ap);
  va_end(ap);
  std::fputc('\n', f);
  std::fclose(f);
}

struct SuiteRef {
  const char *name;
  ai::int32 version;
  const void **ptr;
};

SuiteRef gSuites[] = {
    {kSPBlocksSuite, kSPBlocksSuiteVersion, (const void **)&sSPBlocks},
    {kAIUnicodeStringSuite, kAIUnicodeStringSuiteVersion, (const void **)&sAIUnicodeString},
    {kAIFilePathSuite, kAIFilePathSuiteVersion, (const void **)&sAIFilePath},
    {kAIFileFormatSuite, kAIFileFormatSuiteVersion, (const void **)&sAIFileFormat},
    {kAIArtSuite, kAIArtSuiteVersion, (const void **)&sAIArt},
    {kAIGroupSuite, kAIGroupSuiteVersion, (const void **)&sAIGroup},
    {kAIPathSuite, kAIPathSuiteVersion, (const void **)&sAIPath},
    {kAIPathStyleSuite, kAIPathStyleSuiteVersion, (const void **)&sAIPathStyle},
    {kAIDocumentSuite, kAIDocumentSuiteVersion, (const void **)&sAIDocument},
    {kAIArtboardSuite, kAIArtboardSuiteVersion, (const void **)&sAIArtboard},
};
const size_t kSuiteCount = sizeof gSuites / sizeof gSuites[0];

// Text suites: optional. Without them the document opens without its text, which is logged.
struct TextSuiteRef {
  const char *name;
  ai::int32 version;
  void *ptr;
};
TextSuiteRef gTextSuites[] = {
    {kAITextFrameSuite, kAITextFrameSuiteVersion, &sAITextFrame},
    {kAIFontSuite, kAIFontSuiteVersion, &sAIFont},
    {kAIATEPaintSuite, kAIATEPaintSuiteVersion, &sAIATEPaint},
    {kAITransformArtSuite, kAITransformArtSuiteVersion, &sAITransformArt},
    IMPORT_TEXT_SUITES
};
const size_t kTextSuiteCount = sizeof gTextSuites / sizeof gTextSuites[0];

// Acquires every suite on construction and releases them on destruction.
class Suites {
public:
  explicit Suites(SPBasicSuite *basic) {
    sSPBasic = basic;
    for (size_t i = 0; i < kSuiteCount; ++i) {
      if (basic->AcquireSuite(gSuites[i].name, gSuites[i].version, gSuites[i].ptr) != kNoErr) {
        logLine("suite missing: %s v%d", gSuites[i].name, int(gSuites[i].version));
        *gSuites[i].ptr = nullptr;
        m_error = kCantHappenErr;
        break;
      }
      m_acquired = i + 1;
    }
  }
  // Acquires the text suites; returns false when one needed to create text is missing.
  bool acquireText() {
    for (size_t i = 0; i < kTextSuiteCount; ++i) {
      const void **ptr = (const void **)gTextSuites[i].ptr;
      if (sSPBasic->AcquireSuite(gTextSuites[i].name, gTextSuites[i].version, ptr) != kNoErr) {
        *ptr = nullptr;
        m_textMissing += std::string(m_textMissing.empty() ? "" : ", ") + gTextSuites[i].name;
      } else {
        m_textAcquired.push_back(i);
      }
    }
    return sAITextFrame && sAIFont && sAIATEPaint && sAITransformArt && sTextRange && sCharFeatures &&
           sParaFeatures && sApplicationPaint && sFont;
  }
  const std::string &textMissing() const { return m_textMissing; }

  ~Suites() {
    for (size_t i : m_textAcquired) {
      sSPBasic->ReleaseSuite(gTextSuites[i].name, gTextSuites[i].version);
      *(const void **)gTextSuites[i].ptr = nullptr;
    }
    for (size_t i = m_acquired; i > 0; --i) {
      sSPBasic->ReleaseSuite(gSuites[i - 1].name, gSuites[i - 1].version);
      *gSuites[i - 1].ptr = nullptr;
    }
  }
  ASErr error() const { return m_error; }

private:
  size_t m_acquired = 0;
  ASErr m_error = kNoErr;
  std::vector<size_t> m_textAcquired;
  std::string m_textMissing;
};

std::string pathOf(const AIFileFormatMessage *msg) {
  return msg->GetFilePath().GetFullPath().as_UTF8();
}

// ---- linked images ----
//
// FreeHand keeps only the file name of a linked image (and the classic Mac volume it was on), often
// without extension. It is looked for near the FreeHand document: its folder and the folder above,
// a few levels deep, by name with or without extension, ignoring case and Unicode normalization.

bool sameName(const std::string &a, const std::string &b) {
  CFStringRef sa = CFStringCreateWithCString(nullptr, a.c_str(), kCFStringEncodingUTF8);
  CFStringRef sb = CFStringCreateWithCString(nullptr, b.c_str(), kCFStringEncodingUTF8);
  bool same = false;
  if (sa && sb)
    same = CFStringCompare(sa, sb, kCFCompareCaseInsensitive | kCFCompareNonliteral) == kCFCompareEqualTo;
  if (sa) CFRelease(sa);
  if (sb) CFRelease(sb);
  return same;
}

std::string findLinked(const std::string &name, const std::string &document) {
  if (name.empty()) return "";
  std::string folder = document.substr(0, document.find_last_of('/'));
  // poner-tipo-freehand.sh copies the documents into "FOLDER (con tipo)"; images stay in FOLDER.
  std::vector<std::string> roots;
  const std::string suffix = " (con tipo)";
  for (std::string f = folder; !f.empty() && roots.size() < 2; f = f.substr(0, f.find_last_of('/'))) {
    roots.push_back(f);
    if (f.size() > suffix.size() && f.compare(f.size() - suffix.size(), suffix.size(), suffix) == 0)
      roots.push_back(f.substr(0, f.size() - suffix.size()));
    if (f.find('/') == std::string::npos || f.find_last_of('/') == 0) break;
  }
  for (const std::string &root : roots) {
    char *paths[] = {const_cast<char *>(root.c_str()), nullptr};
    FTS *fts = fts_open(paths, FTS_PHYSICAL | FTS_NOCHDIR, nullptr);
    if (!fts) continue;
    std::string found;
    int seen = 0;
    while (FTSENT *e = fts_read(fts)) {
      if (++seen > 20000) break;
      if (e->fts_info == FTS_D && e->fts_level >= 4) { fts_set(fts, e, FTS_SKIP); continue; }
      if (e->fts_info != FTS_F) continue;
      std::string file = e->fts_name;
      const size_t dot = file.find_last_of('.');
      if (sameName(file, name) || (dot != std::string::npos && dot > 0 && sameName(file.substr(0, dot), name))) {
        found = e->fts_path;
        break;
      }
    }
    fts_close(fts);
    if (!found.empty()) return found;
  }
  return "";
}

// ---- writing the model into the current Illustrator document ----

class Writer {
public:
  Writer(const flyhand::Model &model, const AIRealRect &artboard) : m_model(model) {
    m_left = artboard.left;
    m_top = artboard.top;
    m_ySign = artboard.top > artboard.bottom ? -1.0 : 1.0;  // API y axis direction
  }

  ASErr write() {
    struct Parent { AIArtHandle group; AIArtHandle mask; };
    std::vector<Parent> parents;
    for (const flyhand::Item &it : m_model.items) {
      AIArtHandle parent = parents.empty() ? nullptr : parents.back().group;
      ASErr err = kNoErr;
      switch (it.kind) {
        case flyhand::Item::GroupOpen: {
          AIArtHandle group = nullptr;
          err = newArt(kGroupArt, parent, &group);
          if (!err && it.clip) err = sAIGroup->SetGroupClipped(group, true);
          if (!err) parents.push_back(Parent{group, nullptr});
          break;
        }
        case flyhand::Item::GroupClose:
          if (!parents.empty()) {
            // Illustrator expects the clipping mask to be the topmost object of the group.
            if (parents.back().mask)
              err = sAIArt->ReorderArt(parents.back().mask, kPlaceInsideOnTop, parents.back().group);
            parents.pop_back();
          }
          break;
        case flyhand::Item::Text:
          if (textEnabled) {
            try {
              err = writeText(it.text, parent);
              if (err) { textFailed++; err = kNoErr; }
            } catch (...) {
              textFailed++;
            }
          }
          break;
        case flyhand::Item::Picture:
          err = writeImage(it.image, parent);
          if (err) { imagesFailed++; err = kNoErr; }
          break;
        case flyhand::Item::Path: {
          AIArtHandle art = nullptr;
          err = writePath(it, parent, &art);
          if (!err && it.clip && art) {
            err = sAIArt->SetArtUserAttr(art, kArtIsClipMask, kArtIsClipMask);
            if (!parents.empty()) parents.back().mask = art;
            clipMasks++;
          }
          break;
        }
      }
      if (err) return err;
    }
    return kNoErr;
  }

  int clipMasks = 0;
  bool textEnabled = false;
  std::string documentPath;
  int imagesLinked = 0, imagesEmbedded = 0, imagesMissing = 0, imagesFailed = 0;
  int missingLinkErrors = 0;  // missing images drawn as a box because the link could not be made
  ASErr missingLinkError = kNoErr;
  int placeErrors = 0;        // placed but could not be fitted to the FreeHand box
  ASErr placeError = kNoErr;
  std::vector<std::string> missingImages;
  int textFrames = 0, textOnPath = 0, textFailed = 0, textRotated = 0;
  std::map<std::string, std::string> missingFonts;  // FreeHand name -> requested (got)

private:
  bool m_fontsIndexed = false;
  std::map<std::string, AIFontKey> m_fonts;
  std::map<std::string, AIFontKey> m_fontCache;

public:

  int truncated = 0;

private:
  ASErr newArt(ai::int16 type, AIArtHandle parent, AIArtHandle *out) {
    return parent ? sAIArt->NewArt(type, kPlaceInsideOnTop, parent, out)
                  : sAIArt->NewArt(type, kPlaceAboveAll, nullptr, out);
  }

  AIRealPoint map(const flyhand::Pt &p) const {
    AIRealPoint r;
    r.h = AIReal(m_left + p.x * 72.0);
    r.v = AIReal(m_top + m_ySign * p.y * 72.0);
    return r;
  }

  static void cmyk(const flyhand::RGB &c, AIColor &out) {
    // Provisional until phase 3 keeps the original CMYK values: naive RGB -> CMYK.
    const double k = 1.0 - std::max(c.r, std::max(c.g, c.b));
    out.kind = kFourColor;
    out.c.f.black = AIReal(k);
    out.c.f.cyan = AIReal(k < 1.0 ? (1.0 - c.r - k) / (1.0 - k) : 0.0);
    out.c.f.magenta = AIReal(k < 1.0 ? (1.0 - c.g - k) / (1.0 - k) : 0.0);
    out.c.f.yellow = AIReal(k < 1.0 ? (1.0 - c.b - k) / (1.0 - k) : 0.0);
  }

  static void style(const flyhand::Style &s, AIPathStyle &ps) {
    ps.Init();
    ps.fillPaint = s.fill;
    if (s.fill) cmyk(s.fillColor, ps.fill.color);
    ps.strokePaint = s.stroke;
    if (s.stroke) {
      cmyk(s.strokeColor, ps.stroke.color);
      ps.stroke.width = AIReal(s.strokeWidth * 72.0);
      ps.stroke.cap = s.cap == 1 ? kAIRoundCap : s.cap == 2 ? kAIProjectingCap : kAIButtCap;
      ps.stroke.join = s.join == 1 ? kAIRoundJoin : s.join == 2 ? kAIBevelJoin : kAIMiterJoin;
      ps.stroke.miterLimit = AIReal(4);
    }
    ps.evenodd = s.evenOdd;
  }

  ASErr writeSubPath(const flyhand::SubPath &sp, const AIPathStyle &ps, AIArtHandle parent, AIArtHandle *out) {
    AIArtHandle path = nullptr;
    ASErr err = newArt(kPathArt, parent, &path);
    if (err) return err;
    if (out) *out = path;
    size_t n = sp.anchors.size();
    if (n > 32767) { n = 32767; truncated++; }
    std::vector<AIPathSegment> segs(n);
    for (size_t i = 0; i < n; ++i) {
      const flyhand::Anchor &a = sp.anchors[i];
      segs[i].p = map(a.p);
      segs[i].in = map(a.in);
      segs[i].out = map(a.out);
      segs[i].corner = a.corner;
    }
    if (!err) err = sAIPath->SetPathSegmentCount(path, ai::int16(n));
    if (!err) err = sAIPath->SetPathSegments(path, 0, ai::int16(n), segs.data());
    if (!err) err = sAIPath->SetPathClosed(path, sp.closed);
    if (!err) err = sAIPathStyle->SetPathStyle(path, &ps);
    return err;
  }

  ASErr writePath(const flyhand::Item &it, AIArtHandle parent, AIArtHandle *out) {
    AIPathStyle ps;
    style(it.style, ps);
    if (it.clip) {  // a clipping mask has no paint of its own
      ps.fillPaint = ps.strokePaint = false;
      ps.clip = true;
    }
    if (it.subPaths.size() == 1) return writeSubPath(it.subPaths[0], ps, parent, out);
    AIArtHandle compound = nullptr;
    ASErr err = newArt(kCompoundPathArt, parent, &compound);
    if (!err) *out = compound;
    for (size_t i = 0; !err && i < it.subPaths.size(); ++i)
      err = writeSubPath(it.subPaths[i], ps, compound, nullptr);
    return err;
  }

  // ---- images ----

  // Maps the placed content's bounds onto the image's corners on the page.
  // Moves and scales the placed art, as it lands after placing (unrotated, at the centre of the
  // view), so that its corners fall on the image's corners on the page.
  ASErr fitArt(AIArtHandle art, const flyhand::Image &im) {
    if (!sAITransformArt) return kCantHappenErr;
    AIRealRect b;
    ASErr err = sAIArt->GetArtBounds(art, &b);
    if (err) return err;
    // The image's (0,0) is its bottom-left corner as seen on the page.
    const double vb = m_ySign < 0 ? std::min(b.top, b.bottom) : std::max(b.top, b.bottom);
    const double vt = m_ySign < 0 ? std::max(b.top, b.bottom) : std::min(b.top, b.bottom);
    const double w = b.right - b.left, h = vt - vb;
    if (std::fabs(w) < 1e-6 || std::fabs(h) < 1e-6) return kCantHappenErr;
    const AIRealPoint q0 = map(im.origin), q1 = map(im.xEnd), q2 = map(im.yEnd);
    AIRealMatrix m;
    m.a = AIReal((q1.h - q0.h) / w);
    m.b = AIReal((q1.v - q0.v) / w);
    m.c = AIReal((q2.h - q0.h) / h);
    m.d = AIReal((q2.v - q0.v) / h);
    m.tx = AIReal(q0.h - m.a * b.left - m.c * vb);
    m.ty = AIReal(q0.v - m.b * b.left - m.d * vb);
    err = sAITransformArt->TransformArt(art, &m, 1, kTransformObjects);
    AIRealRect a = b;
    sAIArt->GetArtBounds(art, &a);
    const double wantH = (q0.h + q1.h + q2.h + (q1.h + q2.h - q0.h)) / 4.0;
    const double wantV = (q0.v + q1.v + q2.v + (q1.v + q2.v - q0.v)) / 4.0;
    bool moved = std::fabs((a.left + a.right) / 2.0 - wantH) < 1.0 && std::fabs((a.top + a.bottom) / 2.0 - wantV) < 1.0;
    const char *how = "transform";
    if (!err && !moved && sAIPlaced) {
      // The placed object kept its place: apply the same matrix to its own matrix.
      err = sAIPlaced->ConcatPlacedMatrix(art, &m);
      sAIArt->GetArtBounds(art, &a);
      moved = std::fabs((a.left + a.right) / 2.0 - wantH) < 1.0 && std::fabs((a.top + a.bottom) / 2.0 - wantV) < 1.0;
      how = "concat";
    }
    logLine("image: %s from %.1f,%.1f,%.1f,%.1f to %.1f,%.1f,%.1f,%.1f want centre %.1f,%.1f %s err=%d", how,
            double(b.left), double(b.top), double(b.right), double(b.bottom), double(a.left), double(a.top),
            double(a.right), double(a.bottom), wantH, wantV, moved ? "ok" : "NOT MOVED", int(err));
    return err;
  }

  ASErr place(const std::string &file, bool embed, AIArtHandle parent, const flyhand::Image &im,
              const std::string &label = "") {
    if (!sAIPlaced) return kCantHappenErr;
    ai::FilePath fp(ai::UnicodeString::FromUTF8(file));
    AIPlaceRequestData req;
    req.m_lPlaceMode = kVanillaPlace;
    req.m_pFilePath = &fp;
    req.m_filemethod = embed ? 1 : 0;
    req.m_disableTemplate = true;
    req.m_doShowParamDialog = false;
    ASErr err = sAIPlaced->ExecPlaceRequest(req);
    if (err || !req.m_hNewArt) return err ? err : kCantHappenErr;
    AIArtHandle art = req.m_hNewArt;
    if (parent) sAIArt->ReorderArt(art, kPlaceInsideOnTop, parent);
    short type = kUnknownArt;
    sAIArt->GetArtType(art, &type);
    // Relinking fits the new file into the same box, as the image had in FreeHand. Set before
    // moving, so that it does not re-fit the image to where it was placed.
    if (type == kPlacedArt) sAIPlaced->SetPlaceOptions(art, ai::kConform, ai::kMidMid, false);
    err = fitArt(art, im);
    if (err) {
      placeErrors++;
      if (!placeError) placeError = err;
      sAIArt->DisposeArt(art);
      return err;
    }
    if (!label.empty()) sAIArt->SetArtName(art, ai::UnicodeString::FromUTF8(label));
    return kNoErr;
  }

  // Linked image whose file is not at hand. Illustrator does not link to a file that does not
  // exist, so the link goes to a stand-in with the original name: a grey TIFF with an X, of the
  // image's size, in ~/Library/Caches/FlyHand/enlaces/DOCUMENT/. In the Links panel it is relinked
  // to the real file, which then fills the same box.
  static bool writeStandIn(const std::string &file, double wInch, double hInch) {
    const int W = 240;
    int H = int(std::lround(W * hInch / std::max(wInch, 0.01)));
    H = std::min(std::max(H, 8), 4000);
    std::vector<unsigned char> px(size_t(W) * H, 0xD8);
    for (int y = 0; y < H; ++y)
      for (int x = 0; x < W; ++x) {
        const double fx = double(x) / (W - 1), fy = double(y) / (H - 1);
        if (x < 2 || y < 2 || x >= W - 2 || y >= H - 2 || std::fabs(fx - fy) * std::min(W, H) < 1.2 ||
            std::fabs(fx + fy - 1) * std::min(W, H) < 1.2)
          px[size_t(y) * W + x] = 0x60;
      }
    const double dpiX = W / std::max(wInch, 0.01), dpiY = H / std::max(hInch, 0.01);
    std::vector<unsigned char> t;
    auto u16 = [&](unsigned v) { t.push_back(v & 255); t.push_back(v >> 8); };
    auto u32 = [&](unsigned v) { u16(v & 0xffff); u16(v >> 16); };
    const unsigned nTags = 12, ifd = 8, extra = ifd + 2 + nTags * 12 + 4, pixels = extra + 16;
    t.insert(t.end(), {'I', 'I', 42, 0});
    u32(ifd);
    u16(nTags);
    auto tag = [&](unsigned id, unsigned type, unsigned count, unsigned value) { u16(id); u16(type); u32(count); u32(value); };
    tag(256, 4, 1, W);
    tag(257, 4, 1, H);
    tag(258, 3, 1, 8);
    tag(259, 3, 1, 1);
    tag(262, 3, 1, 1);
    tag(273, 4, 1, pixels);
    tag(277, 3, 1, 1);
    tag(278, 4, 1, H);
    tag(279, 4, 1, unsigned(px.size()));
    tag(282, 5, 1, extra);
    tag(283, 5, 1, extra + 8);
    tag(296, 3, 1, 2);
    u32(0);
    u32(unsigned(std::lround(dpiX * 1000))); u32(1000);
    u32(unsigned(std::lround(dpiY * 1000))); u32(1000);
    t.insert(t.end(), px.begin(), px.end());
    FILE *f = std::fopen(file.c_str(), "wb");
    if (!f) return false;
    const bool ok = std::fwrite(t.data(), 1, t.size(), f) == t.size();
    return std::fclose(f) == 0 && ok;
  }

  ASErr missingLink(const flyhand::Image &im, AIArtHandle parent) {
    if (!sAIPlaced || im.name.empty()) return kCantHappenErr;
    const char *home = std::getenv("HOME");
    std::string dir = std::string(home && *home ? home : "/tmp") + "/Library/Caches/FlyHand";
    mkdir(dir.c_str(), 0755);
    dir += "/enlaces";
    mkdir(dir.c_str(), 0755);
    std::string doc = documentPath.substr(documentPath.find_last_of('/') + 1);
    dir += "/" + doc;
    mkdir(dir.c_str(), 0755);
    std::string name = im.name;
    for (char &c : name)
      if (c == '/' || c == ':') c = '-';
    const std::string file = dir + "/" + name + ".tif";
    const double w = std::hypot(im.xEnd.x - im.origin.x, im.xEnd.y - im.origin.y);
    const double h = std::hypot(im.yEnd.x - im.origin.x, im.yEnd.y - im.origin.y);
    if (!writeStandIn(file, w, h)) return kCantHappenErr;
    std::string label = "Falta: " + im.name;
    if (!im.volume.empty()) label += " (" + im.volume + ")";
    return place(file, false, parent, im, label);
  }

  // Where the image cannot be placed: a box with an X, as FreeHand shows a missing link, named
  // after the file so it can be found in the Layers panel and relinked by hand.
  ASErr placeholder(const flyhand::Image &im, AIArtHandle parent) {
    AIArtHandle group = nullptr;
    ASErr err = newArt(kGroupArt, parent, &group);
    if (err) return err;
    std::string label = "Imagen no encontrada: " + (im.name.empty() ? std::string("sin nombre") : im.name);
    if (!im.volume.empty()) label += " (" + im.volume + ")";
    sAIArt->SetArtName(group, ai::UnicodeString::FromUTF8(label));
    flyhand::Style st;
    st.stroke = true;
    st.strokeWidth = 0.5 / 72.0;
    AIPathStyle ps;
    style(st, ps);
    const flyhand::Pt o = im.origin, x = im.xEnd, y = im.yEnd;
    const flyhand::Pt xy{x.x + y.x - o.x, x.y + y.y - o.y};
    auto anchor = [](const flyhand::Pt &p) { flyhand::Anchor a; a.p = a.in = a.out = p; return a; };
    flyhand::SubPath box, d1, d2;
    box.closed = true;
    box.anchors = {anchor(o), anchor(x), anchor(xy), anchor(y)};
    d1.anchors = {anchor(o), anchor(xy)};
    d2.anchors = {anchor(x), anchor(y)};
    for (const flyhand::SubPath *sp : {&box, &d1, &d2}) {
      err = writeSubPath(*sp, ps, group, nullptr);
      if (err) return err;
    }
    return kNoErr;
  }

  ASErr writeImage(const flyhand::Image &im, AIArtHandle parent) {
    if (!im.data.empty()) {
      // Embedded in the FreeHand document: written out next to the cache and embedded.
      const char *ext = im.mime == "image/tiff" ? "tif" : im.mime == "image/jpeg" ? "jpg" :
                        im.mime == "image/png" ? "png" : im.mime == "image/bmp" ? "bmp" : nullptr;
      if (ext) {
        const char *home = std::getenv("HOME");
        std::string dir = std::string(home && *home ? home : "/tmp") + "/Library/Caches/FlyHand";
        mkdir(dir.c_str(), 0755);
        const std::string file = dir + "/imagen-" + std::to_string(++m_embeddedCount) + "." + ext;
        if (FILE *f = std::fopen(file.c_str(), "wb")) {
          const bool ok = std::fwrite(im.data.data(), 1, im.data.size(), f) == im.data.size();
          std::fclose(f);
          if (ok && place(file, true, parent, im) == kNoErr) { imagesEmbedded++; return kNoErr; }
        }
      }
    }
    const std::string found = findLinked(im.name, documentPath);
    if (!found.empty() && place(found, false, parent, im) == kNoErr) {
      imagesLinked++;
      return kNoErr;
    }
    imagesMissing++;
    missingImages.push_back(im.name + (im.volume.empty() ? "" : " (" + im.volume + ")"));
    const ASErr linkErr = missingLink(im, parent);
    if (!linkErr) return kNoErr;
    missingLinkErrors++;
    if (!missingLinkError) missingLinkError = linkErr;
    return placeholder(im, parent);
  }

  int m_embeddedCount = 0;

  // ---- text ----

  static std::u16string utf16(const std::string &utf8) {
    ai::UnicodeString u = ai::UnicodeString::FromUTF8(utf8);
    std::basic_string<ASUnicode> w = u.as_ASUnicode();
    return std::u16string(w.begin(), w.end());
  }

  // FreeHand stores the font name (usually PostScript); bold and italic may come as flags.
  // Font matching. FreeHand on classic Mac OS stores the font menu name, often with the
  // style prefix of Adobe Type 1 screen fonts ("B Futura Bold", "BI Times BoldItalic",
  // "LB Helvetica Black") or the bare family ("Times"). Every installed font is indexed by
  // its PostScript and full names without spaces, hyphens or case, and the FreeHand name is
  // compared in the same form, with the usual regular-style suffixes as a fallback.
  static std::string norm(const std::string &s) {
    std::string out;
    for (char ch : s)
      if (ch != ' ' && ch != '-' && ch != '_' && ch != '.') out += char(std::tolower((unsigned char)ch));
    return out;
  }

  void indexFonts() {
    if (m_fontsIndexed) return;
    m_fontsIndexed = true;
    ai::int32 count = 0;
    if (sAIFont->CountFonts(&count)) return;
    char buf[256];
    for (ai::int32 i = 0; i < count; ++i) {
      AIFontKey key = nullptr;
      if (sAIFont->IndexFontList(i, &key) || !key) continue;
      if (!sAIFont->GetPostScriptFontName(key, buf, sizeof buf)) m_fonts.emplace(norm(buf), key);
      if (!sAIFont->GetFullFontName(key, buf, sizeof buf)) m_fonts.emplace(norm(buf), key);
    }
  }

  AIFontKey lookupFont(const std::string &name, bool bold, bool italic) {
    std::vector<std::string> bases(1, name);
    // Type 1 screen-font style prefix: one to three capitals and a space.
    size_t sp = name.find(' ');
    if (sp >= 1 && sp <= 3 && sp + 1 < name.size()) {
      bool caps = true;
      for (size_t i = 0; i < sp; ++i) caps = caps && std::isupper((unsigned char)name[i]);
      if (caps) bases.push_back(name.substr(sp + 1));
    }
    std::vector<std::string> cands;
    for (const std::string &b : bases) {
      const std::string n = norm(b);
      const bool hasStyle = n.find("bold") != std::string::npos || n.find("italic") != std::string::npos ||
                            n.find("oblique") != std::string::npos;
      if (!hasStyle && bold && italic) { cands.push_back(n + "bolditalic"); cands.push_back(n + "boldoblique"); }
      else if (!hasStyle && bold) cands.push_back(n + "bold");
      else if (!hasStyle && italic) { cands.push_back(n + "italic"); cands.push_back(n + "oblique"); }
      cands.push_back(n);
      for (const char *suffix : {"roman", "regular", "book", "medium", "plain"}) cands.push_back(n + suffix);
    }
    for (const std::string &c : cands) {
      auto it = m_fonts.find(c);
      if (it != m_fonts.end()) return it->second;
    }
    return nullptr;
  }

public:
  // PostScript name to write in the .ai: the installed font's own name when it is installed (so
  // Illustrator uses it), otherwise the name guessed from FreeHand's, which Illustrator then
  // reports as missing and lets the user replace.
  std::string psName(const flyhand::Span &sp) {
    if (sp.font.empty()) return "";
    indexFonts();
    if (AIFontKey key = lookupFont(sp.font, sp.bold, sp.italic)) {
      char buf[256] = "";
      if (!sAIFont->GetPostScriptFontName(key, buf, sizeof buf) && buf[0]) return buf;
    }
    const std::string ps = flyhand::postScriptGuess(sp.font, sp.bold, sp.italic);
    missingFonts[sp.font] = ps;
    return ps;
  }

private:
  bool findFont(const flyhand::Span &sp, ATE::IFont &out) {
    if (sp.font.empty()) return false;
    const std::string cacheKey = sp.font + (sp.bold ? "|b" : "|") + (sp.italic ? "i" : "");
    auto cached = m_fontCache.find(cacheKey);
    AIFontKey key = nullptr;
    if (cached != m_fontCache.end()) {
      key = cached->second;
    } else {
      indexFonts();
      key = lookupFont(sp.font, sp.bold, sp.italic);
      if (!key) {
        // Not installed: ask Illustrator for the font by name with substitution allowed, so the
        // text keeps the original font as a missing font and Illustrator offers to replace it
        // (Type > Resolve Missing Fonts), instead of silently using the default font.
        const std::string ps = flyhand::postScriptGuess(sp.font, sp.bold, sp.italic);
        AIFontKey sub = nullptr;
        if (sAIFont->FindFont(ps.c_str(), kAIAnyFontTechnology, kNativeAIScript, true, &sub) == kNoErr && sub) {
          key = sub;
          char got[256] = "";
          sAIFont->GetPostScriptFontName(sub, got, sizeof got);
          missingFonts[sp.font] = ps + " (" + got + ")";
        } else {
          missingFonts[sp.font] = ps + " (no substitute)";
        }
      }
      m_fontCache[cacheKey] = key;
    }
    if (key) {
      FontRef ref = nullptr;
      if (sAIFont->FontFromFontKey(key, &ref) == kNoErr && ref) {
        out = ATE::IFont(ref);
        return true;
      }
    }
    return false;
  }

  ASErr writeText(const flyhand::TextFrame &t, AIArtHandle parent) {
    double maxSize = 0;
    for (const flyhand::Paragraph &p : t.paragraphs)
      for (const flyhand::Span &sp : p.spans) maxSize = std::max(maxSize, sp.size);
    if (maxSize <= 0) maxSize = 12;

    AIArtHandle frame = nullptr;
    const AIRealPoint c = map(t.center);
    ASErr err = kNoErr;
    if (!t.path.empty()) {
      // Text on a path: the path, unpainted, carries the text from its start to its end.
      AIPathStyle ps;
      ps.Init();
      ps.fillPaint = ps.strokePaint = false;
      AIArtHandle path = nullptr;
      err = writeSubPath(t.path[0], ps, parent, &path);
      if (err) return err;
      const size_t n = t.path[0].anchors.size();
      const AIReal endT = AIReal(t.path[0].closed ? n : n - 1);
      err = sAITextFrame->NewOnPathText(kPlaceAbove, path, kHorizontalTextOrientation, path, 0, endT, nullptr, false,
                                       &frame);
      if (err) return err;
      textOnPath++;
    } else {
    // Unrotated box centred on the FreeHand box. It grows downwards so that text set with a
    // substitute font never ends up hidden as overflow.
    double w = t.width * 72.0, h = t.height * 72.0;
    if (w < 1) w = 1000;  // FreeHand auto-width block without a stored width
    const double top = c.v - m_ySign * h / 2.0;
    const double bottom = top + m_ySign * (h + std::max(h * 0.5, maxSize * 3));
    const double left = c.h - w / 2.0, right = c.h + w / 2.0;

    AIArtHandle box = nullptr;
    err = newArt(kPathArt, parent, &box);
    if (err) return err;
    AIPathSegment segs[4];
    const double xs[4] = {left, right, right, left}, ys[4] = {top, top, bottom, bottom};
    for (int i = 0; i < 4; ++i) {
      segs[i].p.h = segs[i].in.h = segs[i].out.h = AIReal(xs[i]);
      segs[i].p.v = segs[i].in.v = segs[i].out.v = AIReal(ys[i]);
      segs[i].corner = true;
    }
    err = sAIPath->SetPathSegmentCount(box, 4);
    if (!err) err = sAIPath->SetPathSegments(box, 0, 4, segs);
    if (!err) err = sAIPath->SetPathClosed(box, true);
    if (err) return err;

    err = sAITextFrame->NewInPathText(kPlaceAbove, box, kHorizontalTextOrientation, box, nullptr, false, &frame);
    if (err) return err;
    }

    // Whole story first, then the attributes of each paragraph and span.
    std::u16string story;
    struct Run { size_t start, end; const flyhand::Span *span; };
    struct ParaRun { size_t start, end; const flyhand::Paragraph *para; };
    std::vector<Run> runs;
    std::vector<ParaRun> paras;
    for (size_t pi = 0; pi < t.paragraphs.size(); ++pi) {
      const flyhand::Paragraph &p = t.paragraphs[pi];
      const size_t pstart = story.size();
      for (const flyhand::Span &sp : p.spans) {
        const size_t start = story.size();
        story += utf16(sp.text);
        if (story.size() > start) runs.push_back(Run{start, story.size(), &sp});
      }
      if (pi + 1 < t.paragraphs.size()) story += u'\r';
      paras.push_back(ParaRun{pstart, story.size(), &p});
    }
    if (story.empty()) return kNoErr;

    TextRangeRef rangeRef = nullptr;
    err = sAITextFrame->GetATETextRange(frame, &rangeRef);
    if (err) return err;
    ATE::ITextRange range(rangeRef);
    range.InsertAfter((const ASUnicode *)story.data(), ATETextDOM::Int32(story.size()));

    for (const ParaRun &pr : paras) {
      ATE::ITextRange r = range.Clone();
      r.SetRange(ATETextDOM::Int32(pr.start), ATETextDOM::Int32(std::min(std::max(pr.end, pr.start + 1), story.size())));
      ATE::IParaFeatures pf;
      static const ATE::ParagraphJustification kAlign[4] = {ATE::kLeftJustify, ATE::kRightJustify,
                                                            ATE::kCenterJustify, ATE::kFullJustifyLastLineLeft};
      pf.SetJustification(kAlign[std::min(std::max(pr.para->align, 0), 3)]);
      r.ReplaceOrAddLocalParaFeatures(pf);
    }

    std::string frameMissing;
    for (const Run &run : runs) {
      const flyhand::Span &sp = *run.span;
      const flyhand::Paragraph *para = nullptr;
      for (const ParaRun &pr : paras)
        if (run.start >= pr.start && run.start < std::max(pr.end, pr.start + 1)) para = pr.para;
      ATE::ITextRange r = range.Clone();
      r.SetRange(ATETextDOM::Int32(run.start), ATETextDOM::Int32(run.end));
      ATE::ICharFeatures cf;
      ATE::IFont font;
      if (findFont(sp, font)) cf.SetFont(font);
      if (!sp.font.empty() && missingFonts.count(sp.font) &&
          frameMissing.find(sp.font) == std::string::npos)
        frameMissing += (frameMissing.empty() ? "" : ", ") + sp.font;
      cf.SetFontSize(ATETextDOM::Real(sp.size > 0 ? sp.size : 12));
      if (para && para->leadingMode != flyhand::Paragraph::Auto) {
        const double size = sp.size > 0 ? sp.size : 12;
        double lead = para->leading;
        if (para->leadingMode == flyhand::Paragraph::Extra) lead = size + para->leading;
        else if (para->leadingMode == flyhand::Paragraph::Proportional) lead = size * para->leading;
        if (lead > 0) {
          cf.SetAutoLeading(false);
          cf.SetLeading(ATETextDOM::Real(lead));
        }
      }
      if (sp.letterSpacing != 0 && sp.size > 0)
        cf.SetTracking(ATETextDOM::Int32(std::lround(sp.letterSpacing / sp.size * 1000.0)));
      if (sp.hScale > 0 && std::fabs(sp.hScale - 1.0) > 0.001) cf.SetHorizontalScale(ATETextDOM::Real(sp.hScale));
      AIColor color;
      if (sp.hasColor) cmyk(sp.color, color);
      else { color.kind = kFourColor; color.c.f.cyan = color.c.f.magenta = color.c.f.yellow = 0; color.c.f.black = 1; }
      ATE::ApplicationPaintRef paintRef = nullptr;
      if (sAIATEPaint->CreateATEApplicationPaint(&color, &paintRef) == kNoErr && paintRef)
        cf.SetFillColor(ATE::IApplicationPaint(paintRef));
      r.ReplaceOrAddLocalCharFeatures(cf);
    }

    // The Layers panel shows which fonts were not installed, so they can be found and replaced.
    if (!frameMissing.empty())
      sAIArt->SetArtName(frame, ai::UnicodeString::FromUTF8("Falta: " + frameMissing));

    if (t.path.empty() && std::fabs(t.rotate) > 0.01) {
      // FreeHand angles are clockwise on a y-down page; rotate about the box centre.
      const double a = m_ySign * t.rotate * M_PI / 180.0, cs = std::cos(a), sn = std::sin(a);
      AIRealMatrix m;
      m.a = AIReal(cs); m.b = AIReal(sn); m.c = AIReal(-sn); m.d = AIReal(cs);
      m.tx = AIReal(c.h - (c.h * cs - c.v * sn));
      m.ty = AIReal(c.v - (c.h * sn + c.v * cs));
      if (sAITransformArt->TransformArt(frame, &m, 1, kTransformObjects) == kNoErr) textRotated++;
    }
    textFrames++;
    return kNoErr;
  }

  const flyhand::Model &m_model;
  double m_left = 0, m_top = 0, m_ySign = -1;
};

ASErr resizeFirstArtboard(const flyhand::Model &model, AIRealRect &rect) {
  ai::ArtboardList list;
  ai::ArtboardProperties props = list.GetArtboardProperties(0);
  ASErr err = props.GetPosition(rect);
  if (err) return err;
  if (model.pageWidth <= 0 || model.pageHeight <= 0) return kNoErr;
  const double sign = rect.top > rect.bottom ? -1.0 : 1.0;
  rect.right = AIReal(rect.left + model.pageWidth * 72.0);
  rect.bottom = AIReal(rect.top + sign * model.pageHeight * 72.0);
  err = props.SetPosition(rect);
  if (!err) err = list.Update(0, props);
  return err;
}

// ---- opening the intermediate .ai ----
//
// The FreeHand document is written as an Illustrator 8 file and Illustrator itself opens it, so
// fonts that are not installed show in its "Missing fonts" dialog and can be replaced. The file
// cannot be opened from inside the read selector, so read() leaves its path here, starts a timer
// and cancels; the timer opens the file as an untitled copy as soon as Illustrator is idle.

AITimerHandle gOpenTimer = nullptr;
std::string gPendingOpen;

std::string cacheFolder() {
  const char *home = std::getenv("HOME");
  std::string dir = std::string(home && *home ? home : "/tmp") + "/Library/Caches/FlyHand";
  mkdir(dir.c_str(), 0755);
  return dir;
}

// Same name as the FreeHand file with .ai: an older copy of the same document is overwritten.
std::string intermediatePath(const std::string &source) {
  std::string base = source.substr(source.find_last_of('/') + 1);
  const size_t dot = base.find_last_of('.');
  if (dot != std::string::npos && dot > 0) base.erase(dot);
  return cacheFolder() + "/" + base + ".ai";
}

ASErr openPending(AITimerMessage *msg) {
  if (sSPBasic == nullptr) sSPBasic = msg->d.basic;
  if (msg->d.basic->AcquireSuite(kAITimerSuite, kAITimerSuiteVersion, (const void **)&sAITimer) == kNoErr) {
    sAITimer->SetTimerActive(msg->timer, false);
    msg->d.basic->ReleaseSuite(kAITimerSuite, kAITimerSuiteVersion);
    sAITimer = nullptr;
  }
  if (gPendingOpen.empty()) return kNoErr;
  const std::string path = gPendingOpen;
  gPendingOpen.clear();
  Suites suites(msg->d.basic);
  if (suites.error()) return suites.error();
  if (msg->d.basic->AcquireSuite(kAIDocumentListSuite, kAIDocumentListSuiteVersion,
                                 (const void **)&sAIDocumentList) != kNoErr) {
    logLine("open: document list suite missing");
    return kNoErr;
  }
  AIDocumentHandle doc = nullptr;
  const ASErr err = sAIDocumentList->Open(ai::FilePath(ai::UnicodeString::FromUTF8(path)), kAICMYKColorModel,
                                          kDialogOff, true, &doc);
  msg->d.basic->ReleaseSuite(kAIDocumentListSuite, kAIDocumentListSuiteVersion);
  sAIDocumentList = nullptr;
  logLine("open: %s err=%d", path.c_str(), int(err));
  return kNoErr;
}

// ---- selectors ----

ASErr startup(SPInterfaceMessage *msg) {
  Suites suites(msg->d.basic);
  if (suites.error()) return suites.error();
  PlatformAddFileFormatData data;
  data.type = 'AGD3';
  data.title = ai::UnicodeString("FreeHand 3-11/MX (FlyHand)");
  data.titleOrder = 0;
  data.extension = ai::UnicodeString("fh3,fh5,fh7,fh8,fh9,fh10,fh11");
  AIFileFormatHandle handle = nullptr;
  ASErr err = sAIFileFormat->AddFileFormat(msg->d.self, "FlyHand FreeHand", &data, kFileFormatRead, &handle,
                                           kNoExtendedOptions);
  // Files copied over the network often lost their extension and their Mac type (resource fork).
  // Accept any file in the Open dialog; the Check selector decides by content.
  ASErr filterErr = kNoErr;
  if (!err) {
    AICreatorTypePair any;
    any.creator = '****';
    any.type = '****';
    filterErr = sAIFileFormat->SetFileFormatFilter(handle, 1, &any, data.extension);
  }
  ASErr timerErr = kCantHappenErr;
  if (!err && msg->d.basic->AcquireSuite(kAITimerSuite, kAITimerSuiteVersion, (const void **)&sAITimer) == kNoErr) {
    timerErr = sAITimer->AddTimer(msg->d.self, "FlyHand open", 1, &gOpenTimer);
    if (!timerErr) sAITimer->SetTimerActive(gOpenTimer, false);
    msg->d.basic->ReleaseSuite(kAITimerSuite, kAITimerSuiteVersion);
    sAITimer = nullptr;
  }
  logLine("startup: AddFileFormat=%d SetFileFormatFilter=%d AddTimer=%d version=%s", int(err), int(filterErr),
          int(timerErr), FLYHAND_VERSION);
  return err;
}

// FreeHand version from the file header ("FH3" or "AGD" + version digit), as libfreehand reads it.
int freehandVersion(const std::string &path) {
  FILE *f = std::fopen(path.c_str(), "rb");
  if (!f) return 0;
  std::vector<char> buf(262144);
  const size_t n = std::fread(buf.data(), 1, buf.size(), f);
  std::fclose(f);
  if (n >= 3 && !std::memcmp(buf.data(), "FH3", 3)) return 3;
  for (size_t i = 0; i + 3 < n; ++i)
    if (buf[i] == 'A' && buf[i + 1] == 'G' && buf[i + 2] == 'D') return (unsigned char)buf[i + 3] == 0x31 ? 5 : (unsigned char)buf[i + 3] - 0x30 + 5;  // AGD1 is FreeHand 5.x (there was no 6)
  return 0;
}

ASErr check(AIFileFormatMessage *msg) {
  Suites suites(msg->d.basic);
  if (suites.error()) return suites.error();
  librevenge::RVNGFileStream input(pathOf(msg).c_str());
  return libfreehand::FreeHandDocument::isSupported(&input) ? kNoErr : kUnknownFormatErr;
}

ASErr read(AIFileFormatMessage *msg) {
  Suites suites(msg->d.basic);
  if (suites.error()) return suites.error();
  const std::string path = pathOf(msg);
  const std::clock_t t0 = std::clock();
  flyhand::Model model;
  try {
    librevenge::RVNGFileStream input(path.c_str());
    if (!libfreehand::FreeHandDocument::isSupported(&input)) return kUnknownFormatErr;
    flyhand::Painter painter(model);
    if (!libfreehand::FreeHandDocument::parse(&input, &painter)) {
      logLine("read: libfreehand could not parse the document");
      return kFlyHandReadErr;
    }
  } catch (...) {
    logLine("read: exception while parsing");
    return kFlyHandReadErr;
  }
  // Experimental, off by default: FLYHAND_AI=1 writes the intermediate .ai and lets Illustrator
  // open it. Tried in 0.4.0: legacy text needs updating by hand, comes out as one line per block
  // and clipping groups broke, so the art is built through the SDK.
  const char *viaAI = std::getenv("FLYHAND_AI");
  if (gOpenTimer && viaAI && *viaAI == '1') {
    AIRealRect none = {0, 0, 0, 0};
    Writer fonts(model, none);
    const bool haveFonts = suites.acquireText() && sAIFont;
    flyhand::FontResolver resolver;
    if (haveFonts) resolver = [&fonts](const flyhand::Span &sp) { return fonts.psName(sp); };
    const std::string ai = intermediatePath(path);
    if (flyhand::writeAI8(model, ai, resolver)) {
      ASErr timerErr = kCantHappenErr;
      if (msg->d.basic->AcquireSuite(kAITimerSuite, kAITimerSuiteVersion, (const void **)&sAITimer) == kNoErr) {
        gPendingOpen = ai;
        timerErr = sAITimer->SetTimerActive(gOpenTimer, true);
        msg->d.basic->ReleaseSuite(kAITimerSuite, kAITimerSuiteVersion);
        sAITimer = nullptr;
      }
      const flyhand::Stats &s = model.stats;
      logLine("read: FreeHand %d -> %s timer=%d paths=%d clipgroups=%d texts=%d missingfonts=%d %.2fs",
              freehandVersion(path), ai.c_str(), int(timerErr), s.paths, s.clipGroups, s.textObjects,
              int(fonts.missingFonts.size()), double(std::clock() - t0) / CLOCKS_PER_SEC);
      if (!fonts.missingFonts.empty()) {
        std::string names;
        for (const auto &f : fonts.missingFonts) names += (names.empty() ? "" : ", ") + f.first + " -> " + f.second;
        logLine("read: fonts not installed: %s", names.c_str());
      }
      if (!timerErr) return kCanceledErr;  // the empty document closes; the timer opens the .ai
      gPendingOpen.clear();
    } else {
      logLine("read: cannot write %s; building the document directly", ai.c_str());
    }
  }
  sAIDocument->SetDocumentColorModel(kDocCMYKColor);
  AIRealRect rect = {0, 0, 0, 0};
  ASErr err = resizeFirstArtboard(model, rect);
  if (err) logLine("read: artboard error %d", int(err));
  Writer writer(model, rect);
  writer.documentPath = path;
  writer.textEnabled = suites.acquireText();
  if (!writer.textEnabled) logLine("read: text suites missing: %s", suites.textMissing().c_str());
  const bool placed = msg->d.basic->AcquireSuite(kAIPlacedSuite, kAIPlacedSuiteVersion, (const void **)&sAIPlaced) == kNoErr;
  if (!placed) sAIPlaced = nullptr;
  err = writer.write();
  if (placed) msg->d.basic->ReleaseSuite(kAIPlacedSuite, kAIPlacedSuiteVersion);
  sAIPlaced = nullptr;
  if (model.stats.images) {
    std::string names;
    for (const std::string &n : writer.missingImages) names += (names.empty() ? "" : ", ") + n;
    logLine("read: images=%d linked=%d embedded=%d missing=%d boxes=%d (err %d) fiterrors=%d (err %d) failed=%d%s%s",
            model.stats.images, writer.imagesLinked, writer.imagesEmbedded, writer.imagesMissing,
            writer.missingLinkErrors, int(writer.missingLinkError), writer.placeErrors, int(writer.placeError),
            writer.imagesFailed, names.empty() ? "" : " not found: ", names.c_str());
  }
  const flyhand::Stats &s = model.stats;
  logLine("read: FreeHand %d err=%d page=%.2fx%.2fin artboard=%.0f,%.0f,%.0f,%.0f groups=%d clipgroups=%d "
          "clipmasks=%d paths=%d anchors=%d gradients=%d bitmaps=%d texts=%d graphics_skipped=%d "
          "truncated=%d textframes=%d textonpath=%d textfailed=%d textrotated=%d missingfonts=%d %.2fs",
          freehandVersion(path), int(err), model.pageWidth, model.pageHeight, double(rect.left), double(rect.top),
          double(rect.right), double(rect.bottom), s.groups, s.clipGroups, writer.clipMasks, s.paths, s.anchors,
          s.gradientFills, s.bitmapFills, s.textObjects, s.graphicObjects, writer.truncated, writer.textFrames,
          writer.textOnPath, writer.textFailed, writer.textRotated, int(writer.missingFonts.size()),
          double(std::clock() - t0) / CLOCKS_PER_SEC);
  if (!writer.missingFonts.empty()) {
    std::string names;
    for (const auto &f : writer.missingFonts) names += (names.empty() ? "" : ", ") + f.first + " -> " + f.second;
    logLine("read: fonts not installed: %s", names.c_str());
  }
  return err;
}

}  // namespace

extern "C" ASAPI ASErr PluginMain(char *caller, char *selector, void *message) {
  try {
    if (!std::strcmp(caller, kSPInterfaceCaller)) {
      if (!std::strcmp(selector, kSPInterfaceStartupSelector)) return startup((SPInterfaceMessage *)message);
      return kNoErr;
    }
    if (!std::strcmp(caller, kSPAccessCaller)) return kNoErr;
    if (!std::strcmp(caller, kCallerAITimer) && !std::strcmp(selector, kSelectorAIGoTimer))
      return openPending((AITimerMessage *)message);
    if (!std::strcmp(caller, kCallerAIFileFormat)) {
      AIFileFormatMessage *msg = (AIFileFormatMessage *)message;
      if (!std::strcmp(selector, kSelectorAICheckFileFormat)) return check(msg);
      if (!std::strcmp(selector, kSelectorAIGoFileFormat) && (msg->option & kFileFormatRead)) return read(msg);
      return kNoErr;
    }
  } catch (...) {
    logLine("PluginMain: exception in %s / %s", caller, selector);
    return kFlyHandReadErr;
  }
  return kSPUnimplementedError;
}
