# Framework-neutral typed class atoms

The library exposes Tailwind as dependency-free, framework-neutral Gleam `Class` atoms that render to ordinary class strings, rather than returning Lustre attributes or modeling CSS properties directly. This preserves composition with any templating library while restoring the autocomplete-driven workflow that makes Tailwind useful.

## Considered Options

- Framework-specific helpers in the core package, rejected to avoid coupling the package to Lustre or any other renderer.
- CSS-property-style functions, rejected because Tailwind users think in utility classes and the goal is discoverable Tailwind class autocomplete.
- Open-ended numeric constructors such as `spacing.p(4)`, rejected because Tailwind's default surface is finite and autocomplete should only suggest valid class atoms.
