# tailwind

Typed Tailwind CSS class atoms for Gleam.

This package is framework-neutral and dependency-light: build `List(tailwind.Class)` values with autocomplete-friendly modules, then render them to the plain class string expected by HTML templating libraries such as Lustre.

```sh
gleam add tailwind
```

```gleam
import tailwind
import tailwind/background
import tailwind/display
import tailwind/flex
import tailwind/spacing
import tailwind/typography
import tailwind/variant

pub fn button_classes() -> String {
  tailwind.render([
    display.flex(),
    flex.items_center(),
    spacing.gap_2(),
    spacing.px_4(),
    spacing.py_2(),
    background.bg_blue_500(),
    variant.hover(background.bg_blue_600()),
    typography.text_white(),
    typography.font_semibold(),
  ])
}
```

With Lustre, pass the rendered string to `attribute.class`:

```gleam
import lustre/attribute

fn class(classes: List(tailwind.Class)) -> attribute.Attribute(msg) {
  attribute.class(tailwind.render(classes))
}
```

Then use only typed class atoms at call sites:

```gleam
html.button(
  [
    class([
      background.bg_blue_500(),
      variant.hover(background.bg_blue_600()),
      spacing.px_4(),
      spacing.py_2(),
      typography.text_white(),
    ]),
  ],
  [element.text("Add")],
)
```

## Design

- The core API is framework-neutral and has no Lustre dependency.
- `Class` is opaque, so typed class lists are not just raw strings.
- `tailwind.custom("...")` is the explicit escape hatch for arbitrary values, project-specific classes, and classes not yet represented by this package.
- Tailwind classes are exposed as concrete functions grouped by category for editor autocomplete, for example `spacing.p_4()` and `background.bg_red_500()`.
- Variants wrap class atoms, for example `variant.hover(background.bg_red_600())` or nested `variant.md(variant.hover(background.bg_blue_600()))`, which renders `md:hover:bg-blue-600`.

## Current surface

This first publishable slice includes core composition plus common display, layout/sizing extras (including float, clear, object-fit/object-position, box-sizing, isolation, aspect-ratio, and columns), flexbox, grid, spacing, background colors and bounded gradients/color stops, typography, border, ring, effect including blur/backdrop-blur, content-none, position, interactivity, accessibility, bounded transition, default animation, bounded transform-control/origin plus numeric rotate/scale/translate/skew helpers, and variant atoms. Variants include responsive, state/form, structural, pseudo-element, media/feature, and max-breakpoint wrappers. The package structure is designed to grow toward the full Tailwind v4 default finite class surface.

## Example app

A static Gleam/Lustre todo app lives in [`examples/lustre_todo`](./examples/lustre_todo). It depends on this package via a local path dependency and uses a tiny Lustre adapter helper around `attribute.class(tailwind.render(classes))` so app code never writes Tailwind classes as raw strings.

The example follows the Lustre quickstart flow and uses `lustre_dev_tools` for the dev server, JavaScript bundle, generated HTML, and Tailwind build:

```sh
cd examples/lustre_todo
gleam run -m lustre/dev start
```

Open <http://localhost:1234>.

For Tailwind v4, the example uses `src/lustre_todo.css` as the Tailwind entry. Because the class strings live in this package's typed helper modules, the CSS entry includes the parent library source:

```css
@import "tailwindcss";
@source "../../../src";
```

## Development

```sh
gleam test
```

### Generated utility modules

Some finite Tailwind utility surfaces are generated from manifests. This currently includes spacing utilities, layout/sizing utilities (including float, clear, object-fit/object-position, box-sizing, isolation, aspect-ratio, and columns), flexbox/grid/alignment utilities, display utilities, bounded position utilities, bounded non-color interactivity utilities, accessibility utilities, bounded effects utilities including blur/backdrop-blur, bounded transition utilities, default animation utilities, bounded transform-control/origin and numeric transform utilities, bounded non-color typography and border/radius utilities, bounded ring utilities, `content-none`, Tailwind v4 default color utilities for background, text color, border color, ring color, ring offset color, and bounded gradient color stops. `tailwind/variant.gleam` remains hand-written for this slice: variants are simple composable prefixes, and the bounded list is small enough to review directly without adding generator or manifest machinery. Dynamic selector and open-ended variant families such as `group-*`, `peer-*`, `has-*`, `not-*`, `nth-*`, arbitrary selectors, arbitrary media/supports/data/aria variants, named groups/peers, and custom breakpoint constructors are intentionally excluded until separately planned and remain available through `tailwind.custom/1`. Color-bearing interactivity utilities such as `accent-*` and `caret-*`, divide, outline, filter/backdrop utilities beyond bounded blur, mask, custom keyframe names, arbitrary durations/easings/transition properties, arbitrary-value utilities, custom-property forms, and other dynamic utilities are intentionally outside this slice until their own reviewed manifests are added and remain available through `tailwind.custom/1`.

Spacing is generated from [`priv/tailwind_utilities/spacing.json`](./priv/tailwind_utilities/spacing.json). Layout and sizing helpers in `tailwind/layout.gleam` are fully generated from [`priv/tailwind_utilities/layout.json`](./priv/tailwind_utilities/layout.json). Flexbox/alignment helpers in `tailwind/flex.gleam` and grid helpers in `tailwind/grid.gleam` are fully generated from [`priv/tailwind_utilities/flex_grid.json`](./priv/tailwind_utilities/flex_grid.json). Display helpers in `tailwind/display.gleam`, position helpers in `tailwind/position.gleam`, interactivity helpers in `tailwind/interactivity.gleam`, and accessibility helpers in `tailwind/accessibility.gleam` are fully generated from [`priv/tailwind_utilities/display_position_interactivity_accessibility.json`](./priv/tailwind_utilities/display_position_interactivity_accessibility.json). Transition helpers in `tailwind/transition.gleam`, animation helpers in `tailwind/animation.gleam`, and transform-control/origin helpers in `tailwind/transform.gleam` are fully generated from [`priv/tailwind_utilities/motion.json`](./priv/tailwind_utilities/motion.json). Effects in `tailwind/effect.gleam` are fully generated from [`priv/tailwind_utilities/effects_borders.json`](./priv/tailwind_utilities/effects_borders.json). Non-color border/radius helpers are generated from that same manifest into their own marker block in `src/tailwind/border.gleam`, alongside the existing border-color marker block generated from [`priv/tailwind_utilities/colors.json`](./priv/tailwind_utilities/colors.json). Non-color typography helpers are generated from [`priv/tailwind_utilities/typography.json`](./priv/tailwind_utilities/typography.json) into their own marker block in `src/tailwind/typography.gleam`, alongside the existing text-color marker block generated from colors. Default colors are generated into marker-delimited sections in `background`, `typography`, and `border` modules. Bounded background gradient directions (`bg-linear-to-*`, `bg-radial`, `bg-conic`) and color stops (`from-*`, `via-*`, `to-*`) are generated from [`priv/tailwind_utilities/visual_design.json`](./priv/tailwind_utilities/visual_design.json) into a separate `background` marker block. Ring and `content-none` helpers are generated from that manifest as full modules. Mixed modules must contain exactly one pair of each relevant marker:

```gleam
// BEGIN GENERATED TYPOGRAPHY UTILITIES
// END GENERATED TYPOGRAPHY UTILITIES

// BEGIN GENERATED BORDER UTILITIES
// END GENERATED BORDER UTILITIES

// BEGIN GENERATED COLOR UTILITIES
// END GENERATED COLOR UTILITIES

// BEGIN GENERATED BACKGROUND GRADIENT UTILITIES
// END GENERATED BACKGROUND GRADIENT UTILITIES
```

```sh
python3 scripts/generate_tailwind_modules.py
python3 scripts/generate_tailwind_modules.py --check
python3 -m unittest scripts.generate_tailwind_modules_test
gleam format
gleam test
```

Run the generator before tests after editing manifests. Use `--check` in validation and CI to fail when generated files are stale without rewriting them. Common token lists are centralized in [`priv/tailwind_utilities/tokens.json`](./priv/tailwind_utilities/tokens.json); token-set migrations must preserve expanded order and must not rename or remove generated public APIs. Token and class names are converted into Gleam identifiers by replacing `-` and `.` with `_`; slash fractions use `_over_` to avoid collisions with decimal tokens; negative classes use a `negative_` prefix; reserved Gleam keywords get a trailing underscore, so `static` is exposed as `position.static_()`.  For example, `0.5` becomes `p_0_5`, `space-x-4` becomes `space_x_4`, `w-1/2` becomes `w_1_over_2`, `flow-root` becomes `flow_root`, `inset-x-1/2` becomes `inset_x_1_over_2`, `-top-4` becomes `negative_top_4`, `pointer-events-none` becomes `pointer_events_none`, `sr-only` becomes `sr_only`, `rounded-ss-lg` becomes `rounded_ss_lg`, `object-scale-down` becomes `object_scale_down`, `object-left-bottom` becomes `object_left_bottom`, `columns-3xs` becomes `columns_3xs`, and `box-border` becomes `box_border`.

Reviewer criteria for variant changes:

- Existing public variant functions are preserved, including `hover`, `focus`, `active`, `disabled`, `visited`, `first`, `last`, `odd`, `even`, `dark`, `sm`, `md`, `lg`, `xl`, and `xl_2`.
- Variant wrappers add no runtime dependencies and use exact Tailwind modifier spelling.
- No dynamic or open-ended variant constructors are added.
- Nested variant order is covered by tests.
- Generated utility workflow remains untouched; running `python3 scripts/generate_tailwind_modules.py` must not modify `src/tailwind/variant.gleam`.

Reviewer criteria for generated utility changes:

- Generated output is deterministic after rerunning `python3 scripts/generate_tailwind_modules.py` and `python3 scripts/generate_tailwind_modules.py --check` passes.
- Existing public functions are not removed or renamed, including hand-written helpers when a module is converted to fully generated output.
- Function names are valid Gleam identifiers.
- Class strings match Tailwind v4 default utility names, including `bg-linear-to-*` gradient directions rather than Tailwind v3 `bg-gradient-to-*` names.
- Tests cover token conversion edge cases such as decimals, axes, slash fractions, `auto`, negative utilities, preserved display APIs, position/interactivity/accessibility prefixes and literals, typography/effect/border prefixes and literals, special colors, default color families, and `950` color shades.
- Typography diffs are confined to the generated typography marker block, border non-color diffs are confined to the generated border marker block, display/position/interactivity/accessibility/effect diffs are full-module generated, and color diffs are confined to the generated color marker blocks unless a hand-written helper is intentionally changed.
- Arbitrary values and custom-property utility forms are not added to generated bindings; `tailwind.custom/1` remains the escape hatch.
- No runtime dependencies are added to the library.
