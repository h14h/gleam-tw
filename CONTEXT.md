# Gleam Tailwind

A Gleam library that exposes the stable Tailwind CSS default design surface as static Gleam types for building class lists with compile-time guidance.

## Language

**Tailwind spec**:
The supported Tailwind CSS default utility surface, default theme tokens, and core variants targeted by this library.
_Avoid_: Tailwind config, project config, arbitrary values

**Default utility surface**:
The set of utility classes available from Tailwind CSS without project-specific customization.
_Avoid_: User utilities, custom classes

**Default theme tokens**:
The named design tokens provided by Tailwind CSS by default, such as colors, spacing, font sizes, and breakpoints.
_Avoid_: Custom theme, design system tokens

**Core variants**:
The built-in Tailwind modifiers supported without project-specific configuration, such as responsive, state, and color-scheme variants.
_Avoid_: Custom variants, arbitrary variants

**Typed class atom**:
A Gleam value representing one valid Tailwind utility class and designed to be discoverable through editor autocomplete.
_Avoid_: CSS property wrapper, component style, semantic bundle, open-ended numeric constructor

**Finite class surface**:
The closed set of Tailwind classes generated from default utilities, default theme tokens, and core variants that the library exposes as concrete Gleam values.
_Avoid_: Dynamic class constructor, arbitrary numeric API

**Class list**:
An ordered collection of typed class atoms that can be rendered into the space-separated class string expected by HTML templating libraries.
_Avoid_: Style object, stylesheet

**Templating integration**:
The boundary where a class list becomes a templating-library attribute, such as a Lustre `class` attribute.
_Avoid_: Framework adapter as core API

**Framework-neutral core**:
The package boundary that exposes typed Tailwind class composition without depending on any specific HTML or UI framework.
_Avoid_: Lustre-specific core, framework-bound API

**Arbitrary values**:
Inline Tailwind values written outside the named default token set, such as `w-[13px]` or `bg-[#ff00aa]`.
_Avoid_: Custom tokens

**User config**:
A consuming project's Tailwind configuration that changes or extends the default Tailwind surface.
_Avoid_: Tailwind spec

## Relationships

- The **Tailwind spec** includes the **Default utility surface**, **Default theme tokens**, and **Core variants**.
- The first version of the library excludes **Arbitrary values** and **User config**.
- **User config** may extend or override the **Tailwind spec**, but is not part of the first version's static package surface.
- A **Class list** contains one or more **Typed class atoms**.
- The **Finite class surface** is exposed as concrete **Typed class atoms**, not open-ended functions like `spacing.p(4)` or `background.red(500)`.
- **Templating integration** renders a **Class list** into the class attribute shape expected by a templating library.
- The **Framework-neutral core** renders class lists into ordinary strings so templating integrations remain optional and external.

## Example dialogue

> **Dev:** "Does the type system know about `bg-red-500` and `hover:bg-red-600`?"
> **Domain expert:** "Yes — those are part of the **Tailwind spec** because they combine default utilities, default theme tokens, and core variants."
>
> **Dev:** "Does it know about `w-[13px]` or my custom `brand` color?"
> **Domain expert:** "No — those are **Arbitrary values** or **User config**, and are outside the first version."

## Flagged ambiguities

- "Tailwind spec" was initially broad enough to include arbitrary values and user configuration — resolved: first version means Tailwind v4 default utility surface, default theme tokens, and core variants only.
- "Static Gleam types" could mean CSS-property modeling or component bundles — resolved: the library primarily exposes autocomplete-friendly **Typed class atoms** that render to Tailwind class strings.
- Lustre is the motivating example for **Templating integration**, but the core library must remain framework-neutral, dependency-free, and fully composable.
- Numeric-looking Tailwind classes are still part of the **Finite class surface** and should be exposed as concrete atoms, because open-ended numeric constructors imply invalid values are acceptable and reduce autocomplete usefulness.
