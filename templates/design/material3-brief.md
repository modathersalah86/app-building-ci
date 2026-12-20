# Design brief — Modern (Material 3)

Use Material 3 Expressive conventions as the default visual language.

- Theme: `ThemeData(useMaterial3: true)`, light and dark via `ThemeMode.system`.
- Color: one clear primary from a dynamic/tonal palette; semantic error/success
  colors; never rely on color alone. Contrast-safe (WCAG AA).
- Type: Material 3 type scale. Body text readable at 135% system text scale.
- Navigation: `NavigationBar` with 3–5 labelled destinations for peer sections;
  `AppBar`/large top app bar for title + primary action. One `FilledButton` per
  screen as the main action; `OutlinedButton`/`TextButton` for secondary.
- Surfaces: `surfaceContainer*` for cards and sheets, 12–20 dp radii, 8/16/24
  dp spacing rhythm. Bottom sheets use detents, never nested sheets.
- Feedback: deterministic progress with haptics on primary actions; skeletons
  for loading, calm empty states with one action, error states with retry.
- Avoid: custom chrome that fights platform conventions, glass-on-card, tiny
  tap targets, em dashes, technical jargon, raw statuses or URLs.
