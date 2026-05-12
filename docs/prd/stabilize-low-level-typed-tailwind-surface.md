# PRD: Stabilize the Low-Level Typed Tailwind Surface

## Problem Statement

Gleam developers can now compose a large **Finite class surface** as typed Tailwind **Typed class atoms**, but the low-level surface is not yet stable enough to confidently publish as a durable API. The current package is useful, but users need confidence that generated helpers match the Tailwind v4 **Tailwind spec**, that unsupported Tailwind features are explicitly documented, and that future generated utility changes will not unexpectedly rename or remove public functions.

## Solution

Stabilize the low-level typed Tailwind API by auditing the generated manifests against Tailwind v4 defaults, completing the remaining high-value static utility families, documenting naming and unsupported-surface policies, strengthening generator validation, and preparing the package for Hex publishing. The result should remain a **Framework-neutral core** that renders ordinary class strings and can be dropped into existing Tailwind projects without requiring a new CSS runtime or stylesheet architecture.

## User Stories

1. As a Gleam/Lustre developer, I want Tailwind utility classes exposed as typed Gleam functions, so that I get autocomplete instead of writing raw class strings.
2. As a Gleam/Lustre developer, I want the typed helpers to match Tailwind v4 class names, so that generated classes work with my existing Tailwind build.
3. As a Gleam/Lustre developer, I want stable function names, so that upgrading the package does not casually break my app.
4. As a Gleam/Lustre developer, I want a clear naming policy for awkward Tailwind names, so that I can predict helper names without searching source.
5. As a Gleam/Lustre developer, I want slash fractions to have predictable names, so that `w-1/2` and `w-1.5` do not collide.
6. As a Gleam/Lustre developer, I want negative utilities to be consistently named, so that I can discover them through autocomplete.
7. As a Gleam/Lustre developer, I want reserved Gleam keywords to have a documented naming convention, so that classes like `static` are still accessible.
8. As a Gleam/Lustre developer, I want arbitrary values to remain available through an explicit escape hatch, so that real Tailwind projects are not blocked by the finite typed surface.
9. As a library maintainer, I want generated files to be checked for staleness in CI, so that manifest changes cannot drift from generated modules.
10. As a library maintainer, I want generator unit tests, so that token expansion, marker replacement, duplicate detection, and check mode can evolve safely.
11. As a library maintainer, I want manifests to use shared token sets where practical, so that repeated Tailwind scales are easier to review.
12. As a library maintainer, I want a Tailwind parity audit, so that invalid helpers and missing default helpers are discovered before publishing.
13. As a library maintainer, I want a coverage document, so that users can see what parts of Tailwind are modeled statically.
14. As a package user, I want unsupported features documented, so that I know when to use global CSS or `custom/1` instead of searching for a missing helper.
15. As a package user, I want the package to avoid pretending to replace CSS, so that browser-level features like View Transitions remain in normal stylesheets.
16. As a package user, I want generated color utilities to cover common color-bearing families, so that I can style real components without dropping to strings.
17. As a package user, I want typed SVG color helpers such as fill and stroke, so that icon styling can stay in typed class lists.
18. As a package user, I want typed outline and divide utilities, so that common form and list styling is discoverable.
19. As a package user, I want typed caret, accent, decoration, and placeholder utilities where they are finite, so that form and text styling is less string-heavy.
20. As a package user, I want filter and backdrop-filter helpers where they are finite, so that modern visual treatments can be typed.
21. As a package user, I want table, visibility, and break utilities where they are finite, so that less common layout primitives are still available.
22. As a package user, I want scroll margin and scroll padding helpers, so that scroll-aware layouts can use typed utilities.
23. As a package user, I want dynamic selector variants to have an explicit design decision, so that I know whether `group-hover`, `peer-focus`, `aria-*`, and `data-*` are supported or intentionally deferred.
24. As a package user, I want the example app to demonstrate typed Tailwind in a real Lustre app, so that I can copy the integration pattern into my own project.
25. As a package user embedding Gleam widgets in an existing TypeScript/Tailwind app, I want this package to emit normal Tailwind class strings, so that my widget works with the host app's existing Tailwind pipeline.
26. As a maintainer, I want Hex metadata and docs to be accurate, so that the first public release looks trustworthy.
27. As a maintainer, I want CI to validate the Lustre example build, so that the motivating integration stays healthy.
28. As a maintainer, I want no framework dependency in the core package, so that non-Lustre templating integrations remain possible.
29. As a future contributor, I want clear reviewer criteria for generated utility changes, so that I can add a Tailwind family without guessing the process.
30. As a future contributor, I want generated modules to have simple source-of-truth manifests, so that I do not hand-edit generated Gleam files.
31. As a future contributor, I want deep generator modules with small public interfaces, so that the generator can be tested independently from generated output.
32. As a future contributor, I want a policy for when CSS belongs in global stylesheets, so that this package does not become an incomplete CSS replacement.

## Implementation Decisions

- Keep the low-level library Tailwind-compatible. The public API continues to expose **Typed class atoms** that render to real Tailwind class strings.
- Preserve the **Framework-neutral core**. The core package must not depend on Lustre or any other templating library.
- Keep `Class` opaque and keep `render`, `to_string`, `custom`, and `unsafe` as the core composition interface.
- Treat generated manifests as the source of truth for finite utility families. Generated Gleam modules should not be edited by hand.
- Keep variants hand-written for the currently bounded static variant surface unless a future design justifies generation.
- Add or complete manifests for the remaining static utility families that still fit the finite Tailwind default model: outline, divide, accent, caret, decoration, placeholder, fill, stroke, filters, backdrop filters, table layout, visibility, break utilities, scroll margin, and scroll padding.
- Make an explicit design decision for dynamic variant families. `group-*`, `peer-*`, `has-*`, `not-*`, `nth-*`, `aria-*`, `data-*`, and `supports-*` should either receive a deliberately designed typed API or remain documented as unsupported static surface.
- Maintain the documented naming conventions: hyphens and dots become underscores, slash fractions become `_over_`, negative classes use `negative_`, and Gleam keywords receive a trailing underscore.
- Add a naming policy document before public release so users can predict helper names and contributors can avoid accidental naming drift.
- Add a coverage document that separates supported **Default utility surface**, supported **Default theme tokens**, supported **Core variants**, explicitly unsupported **Arbitrary values**, and unsupported **User config**.
- Keep `custom/1` as the explicit escape hatch for arbitrary values, project-specific classes, plugins, custom variants, and features outside the typed surface.
- Stabilize the generator as a deep module: token expansion, utility generation, duplicate checking, marker replacement, and stale-file checking should remain testable through small Python functions.
- Improve manifest validation where practical: unknown token sets, duplicate function names, invalid marker counts, and stale generated files should fail deterministically.
- Run a Tailwind parity audit against Tailwind v4 defaults. The audit should identify missing default finite utilities, invalid class names, and any v3/v4 spelling mismatches.
- Keep browser-level CSS features outside the typed utility surface. View Transitions, global keyframes, cascade layers, base styles, custom properties, and complex selectors belong in normal stylesheets.
- Continue using the Lustre todo app as the integration example, but keep it out of the core API contract.
- Prepare publishing metadata and Hex docs only after the surface policy and parity audit are complete.

## Testing Decisions

- Good tests should assert externally visible behavior: rendered class strings, stale generated-file detection, duplicate-name failures, marker validation, and example build success.
- Tests should not assert generator implementation details such as loop structure or private helper sequencing except where those helpers are intentionally treated as the deep module interface.
- Existing render-string tests are prior art for generated utilities. New utility families should add representative tests covering special tokens, numeric tokens, negative tokens, slash fractions, colors, and preserved public APIs.
- Generator unit tests are prior art for token expansion, unknown token-set errors, duplicate detection, marker validation, and `--check` stale-file behavior. New generator behavior should extend these tests.
- Add or preserve CI checks for generator `--check`, Python generator unit tests, Gleam formatting, root Gleam tests, and Lustre example build/tests.
- Add tests for any dynamic variant API only after the API design is accepted. These tests should verify exact modifier ordering and output strings.
- Add coverage/parity checks where practical. A generated surface summary or manifest audit script is preferable to manually counting functions in generated files.
- The Lustre example should continue to build through Lustre Dev Tools. Behavioral tests for design switching are useful but secondary to the low-level API stabilization work.

## Out of Scope

- Building the higher-level Gleam-native convenience layer on top of the Tailwind-compatible atoms.
- Replacing Tailwind or generating standalone CSS.
- Modeling project-specific Tailwind configuration.
- Modeling arbitrary values as static functions.
- Supporting Tailwind plugins as first-class typed APIs.
- Moving browser/page-level CSS features such as View Transitions, global keyframes, cascade layers, base styles, and custom properties into typed utility classes.
- Adding a framework-specific Lustre dependency to the core package.
- Changing the `Class` representation or replacing the existing render-to-string model.

## Further Notes

The product direction is now clear: the package should remain a Tailwind-compatible low-level atom library. A future second layer can provide a more Gleam-native ergonomic API while still emitting the same typed Tailwind `Class` values. That second layer should wait until the low-level surface has a documented naming policy, an explicit unsupported-surface policy, and a parity-audited default Tailwind coverage baseline.

Issue tracker publishing was not completed because this repository has no configured remote or issue tracker metadata. This PRD is saved as a local project document and should be copied into the chosen tracker with the `ready-for-agent` label once tracking is configured.
