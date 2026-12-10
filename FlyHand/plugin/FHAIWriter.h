// SPDX-License-Identifier: MPL-2.0
// FlyHand: writes a flyhand::Model as an Illustrator 8 document (the legacy text .ai format).
//
// Illustrator opens this format natively. Fonts are written by name, so Illustrator reports the
// ones that are not installed and lets the user replace them ("Fuentes no disponibles"), which a
// plug-in cannot do through the SDK. Independent from the Illustrator SDK: fhdump uses it too.
#pragma once

#include <functional>
#include <string>

#include "FHModel.h"

namespace flyhand {

// Returns the PostScript name to write for a span's font.
using FontResolver = std::function<std::string(const Span &)>;

// PostScript-style name guessed from a FreeHand font menu name ("B Futura Bold" -> "Futura-Bold").
std::string postScriptGuess(const std::string &name, bool bold, bool italic);

// Writes the document; returns false if the file cannot be written.
bool writeAI8(const Model &model, const std::string &path, const FontResolver &fonts);

}  // namespace flyhand
