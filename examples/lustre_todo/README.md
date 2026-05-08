# Lustre Todo Example

A static frontend todo showcase built with Gleam, Lustre, Lustre Dev Tools, and the parent `tailwind` package via a local path dependency.

The app includes exactly five selectable designs for the same todo state:

- Clean Slate
- Midnight Neon
- Warm Paper
- Garden Bento
- Candy Pop

Switching designs changes the page, shell, controls, todo items, and text treatment while preserving the current input and todos.

## Run

```sh
cd examples/lustre_todo
gleam run -m lustre/dev start
```

or with the npm alias:

```sh
npm run dev
```

Open <http://localhost:1234>.

## Tailwind

Tailwind is built by Lustre Dev Tools from `src/lustre_todo.css`:

```css
@import "tailwindcss";
@source "../../../src";
@source ".";
```

The source lines are important because the rendered Tailwind class strings come from the parent package's typed helper modules and are composed from local Gleam source. The app source uses typed `tailwind.Class` helpers only; it does not use raw Tailwind class strings, `tailwind.custom`, or unsafe escape hatches.

The Gleam app renders class lists through one local helper:

```gleam
fn class(classes: List(tailwind.Class)) -> attribute.Attribute(msg) {
  attribute.class(tailwind.render(classes))
}
```

## Build

```sh
gleam run -m lustre/dev build
```

or:

```sh
npm run build
```

The production output is written to `dist/`.

## Validation

From the repository root:

```sh
gleam build
gleam test
```

From this example directory:

```sh
gleam run -m lustre/dev build
gleam test
```
