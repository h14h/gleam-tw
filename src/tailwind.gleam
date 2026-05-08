//// Typed Tailwind CSS class atoms for Gleam.
////
//// The core package is framework-neutral: compose `List(Class)` values and
//// render them to the string expected by your HTML or templating library.

import tailwind/class

pub type Class =
  class.Class

pub fn custom(class_name: String) -> Class {
  class.custom(class_name)
}

pub fn unsafe(class_name: String) -> Class {
  class.unsafe(class_name)
}

pub fn render(classes: List(Class)) -> String {
  class.render(classes)
}

pub fn to_string(class_atom: Class) -> String {
  class.to_string(class_atom)
}
