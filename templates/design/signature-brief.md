# Design brief — Signature (world-class mobile)

Design an app that feels crafted by a top studio: distinctive, thumb-friendly,
unmistakably human. Not a phone frame with generic cards. Source deeper tokens,
component recipes, layouts, motion and anti-slop checks from the bundled
`dribbble-world-class-mobile-design/` skill in this folder when needed.

## 1. Pick a mode first, state it in the summary

| Mode | Use for | Rule |
| --- | --- | --- |
| Expressive Consumer | social, lifestyle, creator, AI companion | characterful palette, one signature motion, one justified risk |
| Crafted Utility | notes, tools, assistants, productivity | familiar patterns + deliberate polish |
| Trust / Finance | banking, trading, wallets | precision, data clarity, 4.5:1 contrast, zero gimmicks |
| Health & Fitness | fitness, meditation, habits | calm hierarchy, large targets, empathetic copy |
| Commerce | shopping, food, booking | storytelling imagery, tactile cards, frictionless checkout |
| Game / Playful | games, kids, education | bold theme, haptics as UI |
| Enterprise / Data | dashboards, ops tools | structure over decoration, filter-first |

If the category is not listed, research before designing: check current
Dribbble/award patterns, platform guidance, user journeys, a competitor
teardown, then synthesize a bespoke token set and signature interaction. Never
invent tokens from memory for an unlisted category.

## 2. Token system

Choose or fork one named theme from `tokens/token-examples.md` (Vault fintech,
Pace fitness, Atelier commerce, Field productivity, etc.). Define:
- semantic colors (background, surface, on-surface, primary, accent, success,
  warning, error) for light AND dark;
- one type family with display/headline/body/label roles and 1.2–1.4 line height;
- spacing scale 4/8/12/16/24/32, radii 8/12/20/28, elevation 0–3;
- one glass treatment only where it has a functional reason — never glass on
  a card that already has a surface color;
- one signature element (e.g. tactile tab bar, morphing sheet, gradient
  progress, springy like button) that appears in the primary flow.

Contrast must stay WCAG AA. All copy readable at 135% text scale.

## 3. Layout & components

Use 2–3 layouts from `patterns/layout-patterns.md`: Stack&Card, Bottom Sheet
Architecture, Bento Mobile, List-First, Carousel, Canvas, Tab&Stack. For each
screen define loading, empty, error and success states.

Use `patterns/component-recipes.md` for thumb-sized buttons (≥48 dp), bottom
tab bar, top bar, bottom sheet detents, cards/lists, skeletons and empty
states. Keep the primary CTA at the bottom of the reachable thumb zone, never
only at the top. One main action per screen; secondary actions quiet.

## 4. Motion & haptics

From `references/motion-system.md`: one spring catalog (response/damping),
paired haptics for primary gestures, 200–400 ms transitions, one signature
motion tied to the app's core action. Respect reduced-motion: no looping or
celebration animation when the user opts out. Motion never blocks input.

## 5. Anti-slop self-check (before shipping)

Run `references/anti-slop-checklist.md`. Minimum:
- no cards-in-cards, no glass-on-card, no top-only CTA;
- touch targets ≥48 dp, labels with every icon, active state not color-only;
- no lorem ipsum, no raw statuses, URLs, tool names or em dashes;
- spacing rhythm consistent, type hierarchy clear, empty states purposeful;
- light and dark both verified, 135% text verified.

## 6. Delivery constraints (non-negotiable)

Generate only pub.dev dependencies, no binary assets or custom fonts, Material
icons/emoji for imagery, `ThemeData(useMaterial3: true)` unless the chosen
theme explicitly overrides it, light + dark, release build compiles, one smoke
test. Keep it a complete working MVP, not a design mockup.
