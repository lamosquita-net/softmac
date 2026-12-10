// SPDX-License-Identifier: MPL-2.0
// FlyHand: conversion of librevenge drawing callbacks into the flyhand::Model.

#include "FHPainter.h"

#include <cmath>
#include <cstdlib>
#include <string>

namespace flyhand {

namespace {

const double kKappa = 0.5522847498307936;  // cubic approximation of a quarter circle

bool parseHex(const librevenge::RVNGProperty *prop, RGB &out) {
  if (!prop) return false;
  std::string s = prop->getStr().cstr();
  if (s.size() != 7 || s[0] != '#') return false;
  const long v = std::strtol(s.c_str() + 1, nullptr, 16);
  out.r = ((v >> 16) & 0xff) / 255.0;
  out.g = ((v >> 8) & 0xff) / 255.0;
  out.b = (v & 0xff) / 255.0;
  return true;
}

std::string str(const librevenge::RVNGPropertyList &pl, const char *key) {
  const librevenge::RVNGProperty *p = pl[key];
  return p ? std::string(p->getStr().cstr()) : std::string();
}

double num(const librevenge::RVNGPropertyList &pl, const char *key, double def = 0) {
  const librevenge::RVNGProperty *p = pl[key];
  return p ? p->getDouble() : def;
}

Anchor corner(double x, double y) {
  Anchor a;
  a.p.x = a.in.x = a.out.x = x;
  a.p.y = a.in.y = a.out.y = y;
  a.corner = true;
  return a;
}

bool same(const Pt &a, const Pt &b) {
  return std::fabs(a.x - b.x) < 1e-6 && std::fabs(a.y - b.y) < 1e-6;
}

// A point is smooth when its two handles are collinear with it and on opposite sides.
void markCorners(SubPath &sp) {
  for (Anchor &a : sp.anchors) {
    const double ix = a.in.x - a.p.x, iy = a.in.y - a.p.y;
    const double ox = a.out.x - a.p.x, oy = a.out.y - a.p.y;
    const double li = std::hypot(ix, iy), lo = std::hypot(ox, oy);
    if (li < 1e-9 || lo < 1e-9) { a.corner = true; continue; }
    const double cross = (ix * oy - iy * ox) / (li * lo);
    const double dot = (ix * ox + iy * oy) / (li * lo);
    a.corner = !(std::fabs(cross) < 1e-3 && dot < 0);
  }
}

}  // namespace

void Painter::startPage(const librevenge::RVNGPropertyList &propList) {
  if (m_model.stats.pages++ == 0) {
    m_model.pageWidth = num(propList, "svg:width");
    m_model.pageHeight = num(propList, "svg:height");
  }
}

void Painter::openGroup(const librevenge::RVNGPropertyList &propList) {
  Item it;
  it.kind = Item::GroupOpen;
  it.clip = propList["flyhand:clip-group"] && propList["flyhand:clip-group"]->getInt();
  m_model.items.push_back(it);
  m_model.stats.groups++;
  if (it.clip) m_model.stats.clipGroups++;
}

void Painter::closeGroup() {
  Item it;
  it.kind = Item::GroupClose;
  m_model.items.push_back(it);
}

Style Painter::currentStyle(const librevenge::RVNGPropertyList &shapeProps) {
  // Properties on the shape itself win over the last setStyle().
  auto get = [&](const char *key) -> const librevenge::RVNGProperty * {
    if (shapeProps[key]) return shapeProps[key];
    return m_style[key];
  };
  Style st;
  const std::string fill = get("draw:fill") ? get("draw:fill")->getStr().cstr() : "none";
  if (fill == "solid") {
    st.fill = true;  // libfreehand writes #000000 when the colour is missing
    parseHex(get("draw:fill-color"), st.fillColor);
  } else if (fill == "gradient") {
    // Gradients arrive in phase 3; meanwhile use the start colour as a flat fill.
    m_model.stats.gradientFills++;
    st.fill = parseHex(get("draw:start-color"), st.fillColor) || parseHex(get("draw:fill-color"), st.fillColor);
  } else if (fill == "bitmap") {
    m_model.stats.bitmapFills++;
  }
  const std::string stroke = get("draw:stroke") ? get("draw:stroke")->getStr().cstr() : "none";
  if (stroke != "none") {
    st.stroke = true;
    if (!parseHex(get("svg:stroke-color"), st.strokeColor)) st.strokeColor = RGB();
    st.strokeWidth = get("svg:stroke-width") ? get("svg:stroke-width")->getDouble() : 0;
    const std::string cap = get("svg:stroke-linecap") ? get("svg:stroke-linecap")->getStr().cstr() : "";
    st.cap = cap == "round" ? 1 : cap == "square" ? 2 : 0;
    const std::string join = get("svg:stroke-linejoin") ? get("svg:stroke-linejoin")->getStr().cstr() : "";
    st.join = join == "round" ? 1 : join == "bevel" ? 2 : 0;
  }
  st.evenOdd = get("svg:fill-rule") && std::string(get("svg:fill-rule")->getStr().cstr()) == "evenodd";
  return st;
}

void Painter::addPath(std::vector<SubPath> &&subPaths, const librevenge::RVNGPropertyList &shapeProps) {
  Item it;
  it.kind = Item::Path;
  it.clip = shapeProps["flyhand:clip-path"] && shapeProps["flyhand:clip-path"]->getInt();
  if (it.clip)
    it.style.evenOdd = shapeProps["svg:fill-rule"] && std::string(shapeProps["svg:fill-rule"]->getStr().cstr()) == "evenodd";
  else
    it.style = currentStyle(shapeProps);
  for (SubPath &sp : subPaths) {
    if (sp.anchors.empty()) continue;
    markCorners(sp);
    m_model.stats.subPaths++;
    m_model.stats.anchors += int(sp.anchors.size());
    it.subPaths.push_back(std::move(sp));
  }
  if (it.subPaths.empty()) return;
  m_model.stats.paths++;
  m_model.items.push_back(std::move(it));
}

std::vector<SubPath> Painter::parsePath(const librevenge::RVNGPropertyListVector *d) {
  std::vector<SubPath> subs;
  if (!d) return subs;
  for (unsigned long i = 0; i < d->count(); ++i) {
    const librevenge::RVNGPropertyList &e = (*d)[i];
    const std::string act = str(e, "librevenge:path-action");
    const double x = num(e, "svg:x"), y = num(e, "svg:y");
    if (act == "M" || subs.empty() || (subs.back().closed && act != "Z")) {
      subs.push_back(SubPath());
      if (act == "M") { subs.back().anchors.push_back(corner(x, y)); continue; }
    }
    SubPath &sp = subs.back();
    if (act == "Z") {
      sp.closed = true;
      if (sp.anchors.size() > 1 && same(sp.anchors.front().p, sp.anchors.back().p)) {
        sp.anchors.front().in = sp.anchors.back().in;
        sp.anchors.pop_back();
      }
      continue;
    }
    if (sp.anchors.empty()) sp.anchors.push_back(corner(x, y));
    Anchor &prev = sp.anchors.back();
    if (act == "C") {
      prev.out = Pt{num(e, "svg:x1"), num(e, "svg:y1")};
      Anchor a = corner(x, y);
      a.in = Pt{num(e, "svg:x2"), num(e, "svg:y2")};
      sp.anchors.push_back(a);
    } else if (act == "Q") {
      const Pt q{num(e, "svg:x1"), num(e, "svg:y1")};
      prev.out = Pt{prev.p.x + 2.0 / 3.0 * (q.x - prev.p.x), prev.p.y + 2.0 / 3.0 * (q.y - prev.p.y)};
      Anchor a = corner(x, y);
      a.in = Pt{x + 2.0 / 3.0 * (q.x - x), y + 2.0 / 3.0 * (q.y - y)};
      sp.anchors.push_back(a);
    } else {
      if (act == "A") m_model.stats.arcs++;  // arcs are rare in FreeHand; drawn as a line for now
      sp.anchors.push_back(corner(x, y));
    }
  }
  return subs;
}

void Painter::drawPath(const librevenge::RVNGPropertyList &propList) {
  const librevenge::RVNGPropertyListVector *d = propList.child("svg:d");
  if (!d) return;
  addPath(parsePath(d), propList);
}

void Painter::drawGraphicObject(const librevenge::RVNGPropertyList &propList) {
  m_model.stats.graphicObjects++;
  if (!propList["flyhand:x0"]) return;  // not an image placed by FlyHand's libfreehand
  Item it;
  it.kind = Item::Picture;
  Image &im = it.image;
  im.origin = Pt{num(propList, "flyhand:x0"), num(propList, "flyhand:y0")};
  im.xEnd = Pt{num(propList, "flyhand:x1"), num(propList, "flyhand:y1")};
  im.yEnd = Pt{num(propList, "flyhand:x2"), num(propList, "flyhand:y2")};
  im.name = str(propList, "flyhand:link-name");
  im.volume = str(propList, "flyhand:link-volume");
  if (const librevenge::RVNGProperty *d = propList["office:binary-data"]) {
    const librevenge::RVNGBinaryData data(d->getStr());
    if (!data.empty()) {
      im.data.assign((const char *)data.getDataBuffer(), data.size());
      im.mime = str(propList, "librevenge:mime-type");
      m_model.stats.imagesEmbedded++;
    }
  }
  m_model.stats.images++;
  m_model.items.push_back(std::move(it));
}

void Painter::drawRectangle(const librevenge::RVNGPropertyList &propList) {
  const double x = num(propList, "svg:x"), y = num(propList, "svg:y");
  const double w = num(propList, "svg:width"), h = num(propList, "svg:height");
  SubPath sp;
  sp.closed = true;
  sp.anchors = {corner(x, y), corner(x + w, y), corner(x + w, y + h), corner(x, y + h)};
  std::vector<SubPath> subs(1, sp);
  addPath(std::move(subs), propList);
}

void Painter::drawEllipse(const librevenge::RVNGPropertyList &propList) {
  const double cx = num(propList, "svg:cx"), cy = num(propList, "svg:cy");
  const double rx = num(propList, "svg:rx"), ry = num(propList, "svg:ry");
  const double rot = num(propList, "librevenge:rotate") * M_PI / 180.0;
  const double c = std::cos(rot), s = std::sin(rot);
  auto tp = [&](double ux, double uy) { return Pt{cx + ux * c - uy * s, cy + ux * s + uy * c}; };
  SubPath sp;
  sp.closed = true;
  const double ux[4] = {rx, 0, -rx, 0}, uy[4] = {0, ry, 0, -ry};
  for (int i = 0; i < 4; ++i) {
    Anchor a;
    a.p = tp(ux[i], uy[i]);
    // Tangent direction for counter-clockwise order in local coordinates.
    const double tx = -uy[i] / (ry ? ry : 1) * rx, ty = ux[i] / (rx ? rx : 1) * ry;
    a.out = tp(ux[i] + kKappa * tx, uy[i] + kKappa * ty);
    a.in = tp(ux[i] - kKappa * tx, uy[i] - kKappa * ty);
    a.corner = false;
    sp.anchors.push_back(a);
  }
  std::vector<SubPath> subs(1, sp);
  addPath(std::move(subs), propList);
}

void Painter::drawPoints(const librevenge::RVNGPropertyList &propList, bool closed) {
  const librevenge::RVNGPropertyListVector *pts = propList.child("svg:points");
  if (!pts) return;
  SubPath sp;
  sp.closed = closed;
  for (unsigned long i = 0; i < pts->count(); ++i)
    sp.anchors.push_back(corner(num((*pts)[i], "svg:x"), num((*pts)[i], "svg:y")));
  std::vector<SubPath> subs(1, sp);
  addPath(std::move(subs), propList);
}

// ---- text ----

namespace {

double points(const librevenge::RVNGProperty *p, double def) {
  if (!p) return def;
  switch (p->getUnit()) {
    case librevenge::RVNG_INCH: return p->getDouble() * 72.0;
    case librevenge::RVNG_TWIP: return p->getDouble() / 20.0;
    default: return p->getDouble();  // RVNG_POINT, RVNG_GENERIC
  }
}

}  // namespace

void Painter::startTextObject(const librevenge::RVNGPropertyList &propList) {
  m_model.stats.textObjects++;
  m_text = Item();
  m_text.kind = Item::Text;
  TextFrame &t = m_text.text;
  t.width = num(propList, "svg:width");
  t.height = num(propList, "svg:height");
  if (propList["flyhand:cx"] && propList["flyhand:cy"]) {
    t.center.x = num(propList, "flyhand:cx");
    t.center.y = num(propList, "flyhand:cy");
  } else {  // librevenge convention: svg:x, svg:y is the top-left corner
    t.center.x = num(propList, "svg:x") + t.width / 2;
    t.center.y = num(propList, "svg:y") + t.height / 2;
  }
  t.rotate = num(propList, "librevenge:rotate");
  if (const librevenge::RVNGPropertyListVector *tp = propList.child("flyhand:text-path")) {
    std::vector<SubPath> subs = parsePath(tp);
    for (SubPath &sp : subs)
      if (sp.anchors.size() > 1) { markCorners(sp); t.path.push_back(std::move(sp)); break; }
    if (!t.path.empty()) m_model.stats.textOnPath++;
  }
  // Text blocks scaled in FreeHand: the box comes scaled, the type sizes do not.
  m_scaleX = num(propList, "flyhand:scale-x", 1);
  m_scaleY = num(propList, "flyhand:scale-y", 1);
  if (!(m_scaleX > 0.01 && m_scaleX < 100)) m_scaleX = 1;
  if (!(m_scaleY > 0.01 && m_scaleY < 100)) m_scaleY = 1;
  m_inText = true;
  m_spanOpen = false;
  m_lastSpan = Span();
}

void Painter::endTextObject() {
  if (!m_inText) return;
  m_inText = false;
  bool empty = true;
  for (const Paragraph &p : m_text.text.paragraphs)
    for (const Span &s : p.spans)
      if (!s.text.empty()) empty = false;
  if (!empty) m_model.items.push_back(std::move(m_text));
  m_text = Item();
}

void Painter::openParagraph(const librevenge::RVNGPropertyList &propList) {
  if (!m_inText) return;
  Paragraph p;
  const std::string align = str(propList, "fo:text-align");
  p.align = align == "end" || align == "right" ? 1 : align == "center" ? 2 : align == "justify" ? 3 : 0;
  const librevenge::RVNGProperty *lt = propList["flyhand:leading-type"];
  const librevenge::RVNGProperty *lh = propList["fo:line-height"];
  if (lt && propList["flyhand:leading"]) {
    const double v = num(propList, "flyhand:leading");
    switch (lt->getInt()) {
      case 0: p.leadingMode = Paragraph::Extra; p.leading = v; break;
      case 1: p.leadingMode = Paragraph::Fixed; p.leading = v; break;
      case 2: p.leadingMode = Paragraph::Proportional; p.leading = v > 5 ? v / 100.0 : v; break;
      default: break;
    }
  } else if (lh) {
    if (lh->getUnit() == librevenge::RVNG_PERCENT) {
      // FreeHand 3: 100 % means automatic leading.
      if (std::fabs(lh->getDouble() - 1.0) > 0.001) {
        p.leadingMode = Paragraph::Proportional;
        p.leading = lh->getDouble();
      }
    } else if (points(lh, 0) > 0) {
      p.leadingMode = Paragraph::Fixed;
      p.leading = points(lh, 0);
    }
  }
  if (p.leadingMode == Paragraph::Fixed || p.leadingMode == Paragraph::Extra) p.leading *= m_scaleY;
  m_text.text.paragraphs.push_back(p);
  m_spanOpen = false;
}

void Painter::openSpan(const librevenge::RVNGPropertyList &propList) {
  if (!m_inText) return;
  Span s;
  s.font = str(propList, "style:font-name");
  s.size = points(propList["fo:font-size"], 12);
  s.bold = str(propList, "fo:font-weight") == "bold";
  s.italic = str(propList, "fo:font-style") == "italic";
  s.hasColor = parseHex(propList["fo:color"], s.color);
  s.letterSpacing = points(propList["fo:letter-spacing"], 0);
  const librevenge::RVNGProperty *sc = propList["style:text-scale"];
  if (sc) s.hScale = sc->getDouble();
  s.size *= m_scaleY;
  s.letterSpacing *= m_scaleY;
  s.hScale *= m_scaleX / m_scaleY;
  currentParagraph().spans.push_back(s);
  m_lastSpan = s;
  m_lastSpan.text.clear();
  m_spanOpen = true;
}

Paragraph &Painter::currentParagraph() {
  if (m_text.text.paragraphs.empty()) m_text.text.paragraphs.push_back(Paragraph());
  return m_text.text.paragraphs.back();
}

void Painter::appendText(const char *utf8) {
  if (!m_inText || !utf8) return;
  Paragraph &p = currentParagraph();
  if (!m_spanOpen || p.spans.empty()) {  // text outside a span keeps the last span's style
    p.spans.push_back(m_lastSpan);
    m_spanOpen = true;
  }
  p.spans.back().text += utf8;
  for (const char *c = utf8; *c; ++c)
    if ((*c & 0xc0) != 0x80) m_model.stats.textChars++;
}

}  // namespace flyhand
