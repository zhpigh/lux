// SPDX-License-Identifier: MIT OR Apache-2.0
#pragma once

// Canonical token header delegation: avoids duplicate lux::tokens::Palette / SpringSpec
// definitions regardless of compiler include search order across lux-ui-win & lux-ui-win-suite.
#include "../../lux-ui-win/include/lux_tokens.hpp"
#include "lux_suite_tokens.hpp"
