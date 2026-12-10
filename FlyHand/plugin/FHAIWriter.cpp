// SPDX-License-Identifier: MPL-2.0
// FlyHand: Illustrator 8 (legacy text .ai) writer. See FHAIWriter.h.
//
// Coordinates: the model is in inches, y down from the page's top-left corner; the file is in
// points, y up from the page's bottom-left corner (the artboard is %AI5_ArtSize).

#include "FHAIWriter.h"

#include <CoreFoundation/CoreFoundation.h>

#include <algorithm>
#include <cctype>
#include <cmath>
#include <cstdio>
#include <map>
#include <set>
#include <vector>

namespace flyhand {

namespace {

std::string num(double v) {
  if (std::fabs(v) < 0.00005) v = 0;
  char b[32];
  std::snprintf(b, sizeof b, "%.4f", v);
  std::string s(b);
  s.erase(s.find_last_not_of('0') + 1);
  if (!s.empty() && s.back() == '.') s.pop_back();
  return s;
}

struct CMYK { double c, m, y, k; };

// Provisional until phase 3 keeps the original CMYK values: naive RGB -> CMYK.
CMYK cmyk(const RGB &c) {
  const double k = 1.0 - std::max(c.r, std::max(c.g, c.b));
  if (k >= 1.0) return {0, 0, 0, 1};
  return {(1.0 - c.r - k) / (1.0 - k), (1.0 - c.g - k) / (1.0 - k), (1.0 - c.b - k) / (1.0 - k), k};
}

std::string color(const RGB &c, const char *op) {
  const CMYK v = cmyk(c);
  return num(v.c) + " " + num(v.m) + " " + num(v.y) + " " + num(v.k) + " " + op + "\n";
}

// PostScript string in Mac OS Roman, the encoding Illustrator 8 uses on the Mac.
std::string psString(const std::string &utf8) {
  std::string bytes;
  CFStringRef s = CFStringCreateWithBytes(nullptr, (const UInt8 *)utf8.data(), CFIndex(utf8.size()),
                                          kCFStringEncodingUTF8, false);
  if (s) {
    const CFIndex len = CFStringGetLength(s);
    CFIndex needed = 0;
    CFStringGetBytes(s, CFRangeMake(0, len), kCFStringEncodingMacRoman, '?', false, nullptr, 0, &needed);
    bytes.resize(size_t(needed));
    CFStringGetBytes(s, CFRangeMake(0, len), kCFStringEncodingMacRoman, '?', false, (UInt8 *)&bytes[0], needed,
                     nullptr);
    CFRelease(s);
  }
  std::string out = "(";
  for (unsigned char ch : bytes) {
    if (ch == '(' || ch == ')' || ch == '\\') { out += '\\'; out += char(ch); }
    else if (ch == '\r') out += "\\r";
    else if (ch == '\n') out += "\\r";
    else if (ch == '\t') out += "\\t";
    else if (ch < 0x20 || ch >= 0x7f) {
      char b[8];
      std::snprintf(b, sizeof b, "\\%03o", ch);
      out += b;
    } else {
      out += char(ch);
    }
  }
  return out + ")";
}

bool samePt(const Pt &a, const Pt &b) { return std::fabs(a.x - b.x) < 1e-7 && std::fabs(a.y - b.y) < 1e-7; }

class Writer {
public:
  Writer(const Model &m, const FontResolver &fonts) : m_model(m), m_fonts(fonts) {
    m_height = m.pageHeight * 72.0;
  }

  std::string run() {
    std::string body;
    struct Open { bool clip; const Item *mask; };
    std::vector<Open> open;
    for (size_t i = 0; i < m_model.items.size(); ++i) {
      const Item &it = m_model.items[i];
      switch (it.kind) {
        case Item::GroupOpen:
          if (it.clip && i + 1 < m_model.items.size() && m_model.items[i + 1].kind == Item::Path &&
              m_model.items[i + 1].clip) {
            // Clipping group: the mask comes first, as the file is drawn in order.
            open.push_back(Open{true, &m_model.items[i + 1]});
            body += "q\n" + path(m_model.items[i + 1], true);
            ++i;
          } else {
            open.push_back(Open{false, nullptr});
            body += "u\n";
          }
          break;
        case Item::GroupClose:
          if (open.empty()) break;
          if (open.back().clip) {
            body += "Q\n";
          } else {
            body += "U\n";
          }
          open.pop_back();
          break;
        case Item::Path:
          if (!it.clip) body += path(it, false);
          break;
        case Item::Picture:  // not written by this experimental route
          break;
        case Item::Text:
          body += text(it.text);
          break;
      }
    }
    while (!open.empty()) {
      body += open.back().clip ? "Q\n" : "U\n";
      open.pop_back();
    }
    return header() + body + trailer();
  }

private:
  double x(const Pt &p) const { return p.x * 72.0; }
  double y(const Pt &p) const { return m_height - p.y * 72.0; }
  std::string xy(const Pt &p) const { return num(x(p)) + " " + num(y(p)); }

  std::string geometry(const SubPath &sp) const {
    std::string g;
    const std::vector<Anchor> &a = sp.anchors;
    const size_t n = a.size();
    if (!n) return g;
    g += xy(a[0].p) + " m\n";
    auto seg = [&](const Anchor &p, const Anchor &q) {
      if (samePt(p.out, p.p) && samePt(q.in, q.p))
        g += xy(q.p) + (q.corner ? " L\n" : " l\n");
      else
        g += xy(p.out) + " " + xy(q.in) + " " + xy(q.p) + (q.corner ? " C\n" : " c\n");
    };
    for (size_t i = 1; i < n; ++i) seg(a[i - 1], a[i]);
    // A closed path ends with a straight segment back to the start unless it is curved.
    if (sp.closed && n > 1 && !(samePt(a[n - 1].out, a[n - 1].p) && samePt(a[0].in, a[0].p))) seg(a[n - 1], a[0]);
    return g;
  }

  std::string path(const Item &it, bool mask) {
    std::string out;
    const Style &s = it.style;
    if (!mask) {
      out += "0 O\n";
      if (s.fill) out += color(s.fillColor, "k");
      if (s.stroke) {
        out += "0 R\n" + color(s.strokeColor, "K");
        out += num(std::max(s.strokeWidth * 72.0, 0.0)) + " w\n";
        out += std::to_string(s.cap) + " J " + std::to_string(s.join) + " j 4 M []0 d\n";
      }
    }
    out += std::string(s.evenOdd ? "1" : "0") + " XR\n";
    const bool compound = it.subPaths.size() > 1;
    if (compound) out += "*u\n";
    size_t last = 0;
    for (size_t k = 0; k < it.subPaths.size(); ++k)
      if (!it.subPaths[k].anchors.empty()) last = k;
    for (size_t k = 0; k < it.subPaths.size(); ++k) {
      const SubPath &sp = it.subPaths[k];
      if (sp.anchors.empty()) continue;
      out += geometry(sp);
      if (mask) {
        // One clipping path made of every subpath.
        if (sp.closed) out += "h\n";
        if (k == last) out += "W n\n";
      } else {
        char op = s.fill && s.stroke ? 'B' : s.fill ? 'F' : s.stroke ? 'S' : 'N';
        if (sp.closed) op = char(std::tolower(op));
        out += std::string(1, op) + "\n";
      }
    }
    if (compound) out += "*U\n";
    return out;
  }

  std::string fontName(const Span &sp) {
    std::string n = m_fonts ? m_fonts(sp) : postScriptGuess(sp.font, sp.bold, sp.italic);
    if (n.empty()) n = "MyriadPro-Regular";
    for (char &c : n)
      if (c == ' ' || c == '(' || c == ')' || c == '/' || c == '[' || c == ']') c = '-';
    m_usedFonts.insert(n);
    return n;
  }

  std::string text(const TextFrame &t) {
    if (t.paragraphs.empty()) return "";
    std::string out;
    double maxSize = 0;
    for (const Paragraph &p : t.paragraphs)
      for (const Span &sp : p.spans) maxSize = std::max(maxSize, sp.size);
    if (maxSize <= 0) maxSize = 12;

    // Box in page points (y up), rotated about its centre. FreeHand angles are clockwise on a
    // y-down page, so they are counter-clockwise here with the opposite sign.
    const double cx = t.center.x * 72.0, cy = m_height - t.center.y * 72.0;
    const double w = t.width * 72.0;
    const double h = t.height * 72.0;
    const double a = -t.rotate * M_PI / 180.0, cs = std::cos(a), sn = std::sin(a);
    auto rot = [&](double dx, double dy) {
      return num(cx + dx * cs - dy * sn) + " " + num(cy + dx * sn + dy * cs);
    };
    const bool area = w >= 1.0;
    // The area grows downwards so that a substitute font never hides text as overflow.
    const double bottom = -h / 2.0 - std::max(h * 0.5, maxSize * 3);
    out += area ? "1 To\n" : "0 To\n";
    const double tx = area ? -w / 2.0 : -w / 2.0, ty = area ? h / 2.0 : h / 2.0 - maxSize * 0.8;
    out += num(cs) + " " + num(sn) + " " + num(-sn) + " " + num(cs) + " " + rot(tx, ty) + " 0 Tp\n";
    if (area) {
      out += rot(-w / 2.0, h / 2.0) + " m\n";
      out += rot(w / 2.0, h / 2.0) + " L\n";
      out += rot(w / 2.0, bottom) + " L\n";
      out += rot(-w / 2.0, bottom) + " L\n";
      out += rot(-w / 2.0, h / 2.0) + " L\n";
      out += "n\n";
    }
    out += "TP\n0 Tr\n0 O\n";
    static const int kAlign[4] = {0, 2, 1, 3};  // ours: left, right, center, justify
    for (size_t pi = 0; pi < t.paragraphs.size(); ++pi) {
      const Paragraph &p = t.paragraphs[pi];
      out += std::to_string(kAlign[std::min(std::max(p.align, 0), 3)]) + " Ta\n";
      for (size_t si = 0; si < p.spans.size(); ++si) {
        const Span &sp = p.spans[si];
        const double size = sp.size > 0 ? sp.size : 12;
        double lead = size * 1.2;
        if (p.leadingMode == Paragraph::Fixed) lead = p.leading;
        else if (p.leadingMode == Paragraph::Extra) lead = size + p.leading;
        else if (p.leadingMode == Paragraph::Proportional) lead = size * p.leading;
        if (lead <= 0) lead = size * 1.2;
        out += "/_" + fontName(sp) + " " + num(size) + " Tf\n";
        out += num(lead) + " 0 Tl\n";
        out += num((sp.hScale > 0 ? sp.hScale : 1) * 100.0) + " Tz\n";
        out += std::to_string(int(std::lround(sp.letterSpacing / size * 1000.0))) + " Tt\n";
        out += "0 Ts\n";
        out += sp.hasColor ? color(sp.color, "k") : "0 0 0 1 k\n";
        std::string txt = sp.text;
        if (si + 1 == p.spans.size() && pi + 1 < t.paragraphs.size()) txt += "\r";
        if (!txt.empty()) out += psString(txt) + " Tx\n";
      }
    }
    out += "(\\r) TX\nTO\n";
    return out;
  }

  std::string header() const {
    const double w = m_model.pageWidth * 72.0, h = m_height;
    std::string s;
    s += "%!PS-Adobe-3.0 \n%%Creator: Adobe Illustrator(R) 8.0\n%%AI8_CreatorVersion: 8.0\n";
    s += "%%Title: (FlyHand)\n%%BoundingBox: 0 0 " + std::to_string(int(std::ceil(w))) + " " +
         std::to_string(int(std::ceil(h))) + "\n";
    s += "%%HiResBoundingBox: 0 0 " + num(w) + " " + num(h) + "\n";
    s += "%%DocumentProcessColors: Cyan Magenta Yellow Black\n";
    bool first = true;
    for (const std::string &f : m_usedFonts) {
      s += (first ? "%%DocumentFonts: " : "%%+ ") + f + "\n";
      first = false;
    }
    s += "%AI5_FileFormat 4.0\n%AI3_ColorUsage: Color\n";
    s += "%AI3_TemplateBox: " + num(w / 2) + " " + num(h / 2) + " " + num(w / 2) + " " + num(h / 2) + "\n";
    s += "%AI3_TileBox: 0 0 " + num(w) + " " + num(h) + "\n%AI3_DocumentPreview: None\n";
    s += "%AI5_ArtSize: " + num(w) + " " + num(h) + "\n%AI5_RulerUnits: 1\n";
    s += "%AI5_ArtFlags: 1 0 0 1 0 0 1 0 0\n%AI5_TargetResolution: 800\n%AI5_NumLayers: 1\n";
    s += "%%EndComments\n%%BeginProlog\n%%EndProlog\n%%BeginSetup\n";
    for (const std::string &f : m_usedFonts) {
      s += "%AI3_BeginEncoding: _" + f + " " + f + "\n";
      s += "[/_" + f + "/" + f + " 0 0 1 TZ\n%AI3_EndEncoding AdobeType\n";
    }
    s += "%%EndSetup\n%AI5_BeginLayer\n1 1 1 1 0 0 0 79 128 255 Lb\n(FreeHand) Ln\n0 A\n";
    return s;
  }

  static std::string trailer() {
    return "LB\n%AI5_EndLayer--\n%%PageTrailer\ngsave annotatepage grestore showpage\n%%Trailer\n%%EOF\n";
  }

  const Model &m_model;
  FontResolver m_fonts;
  double m_height = 0;
  std::set<std::string> m_usedFonts;
};

}  // namespace

std::string postScriptGuess(const std::string &name, bool bold, bool italic) {
  std::string rest = name;
  const size_t sp = name.find(' ');
  if (sp >= 1 && sp <= 3 && sp + 1 < name.size()) {
    bool caps = true;
    for (size_t i = 0; i < sp; ++i) caps = caps && std::isupper((unsigned char)name[i]);
    if (caps) rest = name.substr(sp + 1);  // Type 1 screen-font style prefix: B, I, BI, LB...
  }
  std::vector<std::string> words;
  for (size_t i = 0; i < rest.size();) {
    size_t j = rest.find(' ', i);
    if (j == std::string::npos) j = rest.size();
    if (j > i) words.push_back(rest.substr(i, j - i));
    i = j + 1;
  }
  if (words.empty()) return name;
  std::string style;
  if (words.size() > 1) {
    std::string last;
    for (char c : words.back()) last += char(std::tolower((unsigned char)c));
    for (const char *w : {"bold", "italic", "oblique", "heavy", "black", "demi", "book", "light", "medium",
                          "roman", "regular"})
      if (last.find(w) != std::string::npos) {
        style = words.back();
        words.pop_back();
        break;
      }
  }
  if (style.empty()) style = bold && italic ? "BoldItalic" : bold ? "Bold" : italic ? "Italic" : "";
  std::string family;
  for (const std::string &w : words) family += w;
  return style.empty() ? family : family + "-" + style;
}

bool writeAI8(const Model &model, const std::string &path, const FontResolver &fonts) {
  Writer w(model, fonts);
  const std::string doc = w.run();
  FILE *f = std::fopen(path.c_str(), "wb");
  if (!f) return false;
  const bool ok = std::fwrite(doc.data(), 1, doc.size(), f) == doc.size();
  return std::fclose(f) == 0 && ok;
}

}  // namespace flyhand
