//// Core typed Tailwind class representation.

import gleam/list
import gleam/string

pub opaque type Class {
  Class(String)
}

/// Create a class atom from a string.
///
/// Use this for project-specific classes, arbitrary values, third-party classes,
/// or Tailwind features not yet represented by this package's finite class surface.
pub fn custom(class: String) -> Class {
  Class(class)
}

/// Alias for `custom`, for callers who want to make the escape hatch explicit.
pub fn unsafe(class: String) -> Class {
  custom(class)
}

/// Render a single typed class atom to its Tailwind class string.
pub fn to_string(class: Class) -> String {
  let Class(value) = class
  value
}

/// Render an ordered class list to the space-separated string expected by HTML.
pub fn render(classes: List(Class)) -> String {
  classes
  |> list.map(to_string)
  |> string.join(" ")
}
