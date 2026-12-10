// SPDX-License-Identifier: MPL-2.0
// FlyHand: intermediate model between libfreehand (librevenge callbacks) and Illustrator.
// Independent from the Illustrator SDK so it can be tested with a command-line tool.
#pragma once

#include <string>
#include <vector>

namespace flyhand {

struct Pt { double x = 0, y = 0; };   // inches, origin top-left of the page, y down

struct Anchor {
  Pt p, in, out;
  bool corner = true;
};

struct SubPath {
  std::vector<Anchor> anchors;
  bool closed = false;
};

struct RGB { double r = 0, g = 0, b = 0; };

struct Style {
  bool fill = false;
  RGB fillColor;
  bool stroke = false;
  RGB strokeColor;
  double strokeWidth = 0;   // inches
  int cap = 0;              // 0 butt, 1 round, 2 square
  int join = 0;             // 0 miter, 1 round, 2 bevel
  bool evenOdd = false;
};

// Text: a FreeHand text block becomes an Illustrator area text frame.
struct Span {
  std::string text;          // UTF-8; '\r' ends a line inside the paragraph
  std::string font;          // FreeHand font name (usually the PostScript name)
  double size = 12;          // points
  bool bold = false, italic = false;
  bool hasColor = false;
  RGB color;
  double letterSpacing = 0;  // points
  double hScale = 1;         // horizontal scale, 1 = 100 %
};

struct Paragraph {
  int align = 0;             // 0 left, 1 right, 2 center, 3 justify
  enum Leading { Auto, Fixed, Proportional, Extra } leadingMode = Auto;
  double leading = 0;        // Fixed, Extra: points; Proportional: 1 = 100 % of the size
  std::vector<Span> spans;
};

struct TextFrame {
  Pt center;                 // inches, page coordinates
  double width = 0, height = 0;  // inches, unrotated box
  double rotate = 0;         // degrees, clockwise on the page (y down)
  std::vector<SubPath> path; // text on a path: the path (first subpath); empty for a text box
  std::vector<Paragraph> paragraphs;
};

struct Item {
  enum Kind { GroupOpen, GroupClose, Path, Text } kind = Path;
  bool clip = false;   // GroupOpen: clipping group ("paste inside"); Path: its clipping mask
  std::vector<SubPath> subPaths;
  Style style;
  TextFrame text;
};

struct Stats {
  int pages = 0, groups = 0, clipGroups = 0, paths = 0, subPaths = 0, anchors = 0;
  int gradientFills = 0, bitmapFills = 0, arcs = 0;
  int textObjects = 0, textOnPath = 0, textChars = 0, graphicObjects = 0, connectors = 0, masterPages = 0;
};

struct Model {
  double pageWidth = 0, pageHeight = 0;  // inches, first page
  std::vector<Item> items;
  Stats stats;
};

}  // namespace flyhand
