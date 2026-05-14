// DesignSystem package — SwiftUI mirror of the Figma design system.
//
// Layering:
//   Tokens/      — raw values (colors, type, spacing, radius)
//   Components/  — composed `BR*` views built from tokens (BRButton, BRAvatar, …)
//
// Conventions:
// - Public surface only. Internal helpers stay `internal`.
// - Every component lives in its own file (BRButton.swift) and ships a
//   companion preview file (BRButton+Preview.swift) with #Preview macros
//   that exercise every variant + state.
// - No hardcoded hex / pt values in components — everything comes from tokens.
// - The package owns no business logic or domain models. It can be dropped
//   into another project unchanged.

import SwiftUI
