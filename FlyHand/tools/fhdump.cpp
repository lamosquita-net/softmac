// SPDX-License-Identifier: MPL-2.0
// fhdump: runs the FlyHand painter over a FreeHand document without Illustrator and prints a summary.
// Prints no file names, so the output can be shared without exposing client documents.

#include <cstdio>
#include <algorithm>
#include <cctype>
#include <cmath>
#include <limits>
#include <set>
#include <string>

#include <libfreehand/libfreehand.h>
#include <librevenge-stream/librevenge-stream.h>

#include "FHAIWriter.h"
#include "FHPainter.h"

// ---- SVG preview of the model (what the plug-in hands to Illustrator) ----

namespace {

std::string hex(const flyhand::RGB &c) {
  char b[8];
  std::snprintf(b, sizeof b, "#%02x%02x%02x", int(c.r * 255 + 0.5), int(c.g * 255 + 0.5), int(c.b * 255 + 0.5));
  return b;
}

std::string esc(const std::string &t) {
  std::string o;
  for (char c : t) {
    if (c == '<') o += "&lt;";
    else if (c == '>') o += "&gt;";
    else if (c == '&') o += "&amp;";
    else if (c == '"') o += "&quot;";
    else if (c == '\r') o += "<br/>";
    else o += c;
  }
  return o;
}

std::string pathData(const flyhand::Item &it) {
  std::string d;
  char b[160];
  for (const flyhand::SubPath &sp : it.subPaths) {
    const auto &a = sp.anchors;
    if (a.empty()) continue;
    std::snprintf(b, sizeof b, "M%.2f %.2f", a[0].p.x * 72, a[0].p.y * 72);
    d += b;
    const size_t n = a.size();
    for (size_t i = 1; i <= n; ++i) {
      if (i == n && !sp.closed) break;
      const flyhand::Anchor &p = a[i - 1], &q = a[i % n];
      std::snprintf(b, sizeof b, " C%.2f %.2f %.2f %.2f %.2f %.2f", p.out.x * 72, p.out.y * 72, q.in.x * 72,
                    q.in.y * 72, q.p.x * 72, q.p.y * 72);
      d += b;
    }
    if (sp.closed) d += " Z";
  }
  return d;
}

// FreeHand menu name without the Type 1 style prefix ("B Futura Bold" -> "Futura Bold").
std::string family(const std::string &name) {
  size_t sp = name.find(' ');
  if (sp >= 1 && sp <= 3 && sp + 1 < name.size()) {
    bool caps = true;
    for (size_t i = 0; i < sp; ++i) caps = caps && std::isupper((unsigned char)name[i]);
    if (caps) return name.substr(sp + 1);
  }
  return name;
}

void writeSvg(const flyhand::Model &m, const char *file) {
  FILE *f = std::fopen(file, "w");
  if (!f) return;
  std::fprintf(f, "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"%.0f\" height=\"%.0f\" viewBox=\"0 0 %.2f %.2f\">\n"
                  "<rect width=\"100%%\" height=\"100%%\" fill=\"#fff\"/>\n",
               m.pageWidth * 72, m.pageHeight * 72, m.pageWidth * 72, m.pageHeight * 72);
  int clipId = 0;
  for (size_t i = 0; i < m.items.size(); ++i) {
    const flyhand::Item &it = m.items[i];
    switch (it.kind) {
      case flyhand::Item::GroupOpen:
        if (it.clip && i + 1 < m.items.size() && m.items[i + 1].kind == flyhand::Item::Path && m.items[i + 1].clip) {
          ++clipId;
          std::fprintf(f, "<clipPath id=\"c%d\"><path d=\"%s\" clip-rule=\"%s\"/></clipPath><g clip-path=\"url(#c%d)\">\n",
                       clipId, pathData(m.items[i + 1]).c_str(), m.items[i + 1].style.evenOdd ? "evenodd" : "nonzero", clipId);
          ++i;
        } else {
          std::fprintf(f, "<g>\n");
        }
        break;
      case flyhand::Item::GroupClose:
        std::fprintf(f, "</g>\n");
        break;
      case flyhand::Item::Path: {
        const flyhand::Style &s = it.style;
        std::fprintf(f, "<path d=\"%s\" fill=\"%s\" fill-rule=\"%s\"", pathData(it).c_str(),
                     s.fill ? hex(s.fillColor).c_str() : "none", s.evenOdd ? "evenodd" : "nonzero");
        if (s.stroke)
          std::fprintf(f, " stroke=\"%s\" stroke-width=\"%.3f\"", hex(s.strokeColor).c_str(), s.strokeWidth * 72);
        std::fprintf(f, "/>\n");
        break;
      }
      case flyhand::Item::Picture: {
        // Placeholder: the image's parallelogram with an X and the file name.
        const flyhand::Image &im = it.image;
        const flyhand::Pt o = im.origin, x = im.xEnd, y = im.yEnd;
        const flyhand::Pt xy{x.x + y.x - o.x, x.y + y.y - o.y};
        std::fprintf(f, "<path d=\"M%.2f %.2f L%.2f %.2f L%.2f %.2f L%.2f %.2f Z M%.2f %.2f L%.2f %.2f M%.2f %.2f L%.2f %.2f\" "
                        "fill=\"none\" stroke=\"#00c\" stroke-width=\"0.5\"/><text x=\"%.2f\" y=\"%.2f\" "
                        "font-size=\"8\" fill=\"#00c\">%s%s</text>\n",
                     o.x * 72, o.y * 72, x.x * 72, x.y * 72, xy.x * 72, xy.y * 72, y.x * 72, y.y * 72, o.x * 72, o.y * 72,
                     xy.x * 72, xy.y * 72, x.x * 72, x.y * 72, y.x * 72, y.y * 72, std::min(o.x, y.x) * 72 + 3,
                     std::min(std::min(o.y, y.y), std::min(x.y, xy.y)) * 72 + 10, esc(im.name).c_str(),
                     im.data.empty() ? "" : " (incrustada)");
        break;
      }
      case flyhand::Item::Text: {
        const flyhand::TextFrame &t = it.text;
        if (!t.path.empty()) {
          // Text on a path: SVG textPath along the same path (red guide).
          static int tpId = 0;
          flyhand::Item guide;
          guide.subPaths = t.path;
          std::fprintf(f, "<path id=\"tp%d\" d=\"%s\" fill=\"none\" stroke=\"#c00\" stroke-width=\"0.3\"/>"
                          "<text><textPath href=\"#tp%d\" startOffset=\"%s\" text-anchor=\"%s\">",
                       ++tpId, pathData(guide).c_str(), tpId,
                       !t.paragraphs.empty() && t.paragraphs[0].align == 2 ? "50%" : "0",
                       !t.paragraphs.empty() && t.paragraphs[0].align == 2 ? "middle" : "start");
          for (const flyhand::Paragraph &p : t.paragraphs)
            for (const flyhand::Span &sp : p.spans)
              std::fprintf(f, "<tspan style=\"font-family:'%s';font-size:%.2fpx;%s%sletter-spacing:%.2fpx\" fill=\"%s\">%s</tspan>",
                           esc(family(sp.font)).c_str(), sp.size, sp.bold ? "font-weight:bold;" : "",
                           sp.italic ? "font-style:italic;" : "", sp.letterSpacing,
                           sp.hasColor ? hex(sp.color).c_str() : "#000", esc(sp.text).c_str());
          std::fprintf(f, "</textPath></text>\n");
          break;
        }
        const double w = t.width * 72, h = t.height * 72;
        const double x = t.center.x * 72 - w / 2, y = t.center.y * 72 - h / 2;
        std::fprintf(f, "<g transform=\"rotate(%.2f %.2f %.2f)\"><rect x=\"%.2f\" y=\"%.2f\" width=\"%.2f\" height=\"%.2f\" "
                        "fill=\"none\" stroke=\"#0a0\" stroke-width=\"0.3\"/>"
                        "<foreignObject x=\"%.2f\" y=\"%.2f\" width=\"%.2f\" height=\"%.2f\">"
                        "<div xmlns=\"http://www.w3.org/1999/xhtml\">",
                     t.rotate, t.center.x * 72, t.center.y * 72, x, y, w, h, x, y, w, h * 1.5 + 36);
        for (const flyhand::Paragraph &p : t.paragraphs) {
          static const char *kAlign[] = {"left", "right", "center", "justify"};
          std::fprintf(f, "<p style=\"margin:0;font-size:0;line-height:0;text-align:%s\">", kAlign[std::min(std::max(p.align, 0), 3)]);
          for (const flyhand::Span &sp : p.spans) {
            double lead = 0;
            if (p.leadingMode == flyhand::Paragraph::Fixed) lead = p.leading;
            else if (p.leadingMode == flyhand::Paragraph::Extra) lead = sp.size + p.leading;
            else if (p.leadingMode == flyhand::Paragraph::Proportional) lead = sp.size * p.leading;
            std::fprintf(f, "<span style=\"font-family:'%s';font-size:%.2fpx;%s%s%scolor:%s;letter-spacing:%.2fpx;"
                            "line-height:%s\">%s</span>",
                         esc(family(sp.font)).c_str(), sp.size, sp.bold ? "font-weight:bold;" : "",
                         sp.italic ? "font-style:italic;" : "",
                         std::fabs(sp.hScale - 1) > 0.01 ? "" : "",
                         sp.hasColor ? hex(sp.color).c_str() : "#000", sp.letterSpacing,
                         lead > 0 ? (std::to_string(lead) + "px").c_str() : "1.2", esc(sp.text).c_str());
          }
          std::fprintf(f, "</p>");
        }
        std::fprintf(f, "</div></foreignObject></g>\n");
        break;
      }
    }
  }
  std::fprintf(f, "</svg>\n");
  std::fclose(f);
}

}  // namespace

int main(int argc, char **argv) {
  if (argc < 2) {
    std::fprintf(stderr, "usage: fhdump FILE [PREVIEW.svg | DOCUMENT.ai]\n");
    return 2;
  }
  librevenge::RVNGFileStream input(argv[1]);
  if (!libfreehand::FreeHandDocument::isSupported(&input)) {
    std::printf("supported=0\n");
    return 1;
  }
  flyhand::Model model;
  flyhand::Painter painter(model);
  const bool ok = libfreehand::FreeHandDocument::parse(&input, &painter);
  double minx = std::numeric_limits<double>::max(), miny = minx, maxx = -minx, maxy = -minx;
  int depth = 0, maxDepth = 0, unbalanced = 0;
  int frames = 0, rotated = 0, narrow = 0, outside = 0, paragraphs = 0;
  std::set<std::string> fonts;
  for (const flyhand::Item &it : model.items) {
    if (it.kind == flyhand::Item::Text) {
      const flyhand::TextFrame &t = it.text;
      frames++;
      if (std::fabs(t.rotate) > 0.01) rotated++;
      if (t.width < 1.0 / 72) narrow++;
      if (t.center.x < 0 || t.center.y < 0 || t.center.x > model.pageWidth || t.center.y > model.pageHeight) outside++;
      for (const flyhand::Paragraph &p : t.paragraphs) {
        paragraphs++;
        for (const flyhand::Span &sp : p.spans) fonts.insert(sp.font);
      }
    }
    if (it.kind == flyhand::Item::GroupOpen) maxDepth = std::max(maxDepth, ++depth);
    if (it.kind == flyhand::Item::GroupClose && --depth < 0) { unbalanced++; depth = 0; }
    for (const flyhand::SubPath &sp : it.subPaths)
      for (const flyhand::Anchor &a : sp.anchors) {
        minx = std::min(minx, a.p.x); maxx = std::max(maxx, a.p.x);
        miny = std::min(miny, a.p.y); maxy = std::max(maxy, a.p.y);
      }
  }
  const flyhand::Stats &s = model.stats;
  std::printf("supported=1 parsed=%d page_in=%.2fx%.2f pages=%d groups=%d clipgroups=%d maxdepth=%d unbalanced=%d "
              "paths=%d subpaths=%d anchors=%d gradients=%d bitmaps=%d arcs=%d text=%d graphics=%d "
              "connectors=%d masters=%d bbox_in=%.2f,%.2f,%.2f,%.2f textframes=%d paragraphs=%d textchars=%d fonts=%d "
              "rotated=%d narrow=%d offpage=%d textonpath=%d images=%d embedded=%d\n",
              ok ? 1 : 0, model.pageWidth, model.pageHeight, s.pages, s.groups, s.clipGroups, maxDepth, unbalanced + depth,
              s.paths, s.subPaths, s.anchors, s.gradientFills, s.bitmapFills, s.arcs, s.textObjects,
              s.graphicObjects, s.connectors, s.masterPages, minx, miny, maxx, maxy, frames, paragraphs, s.textChars,
              int(fonts.size()), rotated, narrow, outside, s.textOnPath, s.images, s.imagesEmbedded);
  if (argc > 2) {
    const std::string out = argv[2];
    if (out.size() > 3 && out.compare(out.size() - 3, 3, ".ai") == 0)
      flyhand::writeAI8(model, out, nullptr);
    else
      writeSvg(model, argv[2]);
  }
  return ok ? 0 : 1;
}
