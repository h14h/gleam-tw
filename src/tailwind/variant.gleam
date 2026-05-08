//// Core Tailwind variants.

import tailwind/class.{type Class, custom, to_string}

fn prefix(name: String, class: Class) -> Class {
  custom(name <> ":" <> to_string(class))
}

// State and form pseudo-class variants.

pub fn hover(class: Class) -> Class {
  prefix("hover", class)
}

pub fn focus(class: Class) -> Class {
  prefix("focus", class)
}

pub fn focus_within(class: Class) -> Class {
  prefix("focus-within", class)
}

pub fn focus_visible(class: Class) -> Class {
  prefix("focus-visible", class)
}

pub fn active(class: Class) -> Class {
  prefix("active", class)
}

pub fn enabled(class: Class) -> Class {
  prefix("enabled", class)
}

pub fn disabled(class: Class) -> Class {
  prefix("disabled", class)
}

pub fn visited(class: Class) -> Class {
  prefix("visited", class)
}

pub fn checked(class: Class) -> Class {
  prefix("checked", class)
}

pub fn indeterminate(class: Class) -> Class {
  prefix("indeterminate", class)
}

pub fn default_(class: Class) -> Class {
  prefix("default", class)
}

pub fn required(class: Class) -> Class {
  prefix("required", class)
}

pub fn valid(class: Class) -> Class {
  prefix("valid", class)
}

pub fn invalid(class: Class) -> Class {
  prefix("invalid", class)
}

pub fn in_range(class: Class) -> Class {
  prefix("in-range", class)
}

pub fn out_of_range(class: Class) -> Class {
  prefix("out-of-range", class)
}

pub fn placeholder_shown(class: Class) -> Class {
  prefix("placeholder-shown", class)
}

pub fn autofill(class: Class) -> Class {
  prefix("autofill", class)
}

pub fn read_only(class: Class) -> Class {
  prefix("read-only", class)
}

pub fn open(class: Class) -> Class {
  prefix("open", class)
}

pub fn target(class: Class) -> Class {
  prefix("target", class)
}

// Structural pseudo-class variants.

pub fn first(class: Class) -> Class {
  prefix("first", class)
}

pub fn last(class: Class) -> Class {
  prefix("last", class)
}

pub fn only(class: Class) -> Class {
  prefix("only", class)
}

pub fn odd(class: Class) -> Class {
  prefix("odd", class)
}

pub fn even(class: Class) -> Class {
  prefix("even", class)
}

pub fn first_of_type(class: Class) -> Class {
  prefix("first-of-type", class)
}

pub fn last_of_type(class: Class) -> Class {
  prefix("last-of-type", class)
}

pub fn only_of_type(class: Class) -> Class {
  prefix("only-of-type", class)
}

pub fn empty(class: Class) -> Class {
  prefix("empty", class)
}

// Pseudo-element variants.

pub fn before(class: Class) -> Class {
  prefix("before", class)
}

pub fn after(class: Class) -> Class {
  prefix("after", class)
}

pub fn first_letter(class: Class) -> Class {
  prefix("first-letter", class)
}

pub fn first_line(class: Class) -> Class {
  prefix("first-line", class)
}

pub fn marker(class: Class) -> Class {
  prefix("marker", class)
}

pub fn selection(class: Class) -> Class {
  prefix("selection", class)
}

pub fn file(class: Class) -> Class {
  prefix("file", class)
}

pub fn placeholder(class: Class) -> Class {
  prefix("placeholder", class)
}

pub fn backdrop(class: Class) -> Class {
  prefix("backdrop", class)
}

// Media and feature variants.

pub fn dark(class: Class) -> Class {
  prefix("dark", class)
}

pub fn motion_safe(class: Class) -> Class {
  prefix("motion-safe", class)
}

pub fn motion_reduce(class: Class) -> Class {
  prefix("motion-reduce", class)
}

pub fn contrast_more(class: Class) -> Class {
  prefix("contrast-more", class)
}

pub fn contrast_less(class: Class) -> Class {
  prefix("contrast-less", class)
}

pub fn portrait(class: Class) -> Class {
  prefix("portrait", class)
}

pub fn landscape(class: Class) -> Class {
  prefix("landscape", class)
}

pub fn print(class: Class) -> Class {
  prefix("print", class)
}

pub fn forced_colors(class: Class) -> Class {
  prefix("forced-colors", class)
}

// Responsive and max-breakpoint variants.

pub fn sm(class: Class) -> Class {
  prefix("sm", class)
}

pub fn md(class: Class) -> Class {
  prefix("md", class)
}

pub fn lg(class: Class) -> Class {
  prefix("lg", class)
}

pub fn xl(class: Class) -> Class {
  prefix("xl", class)
}

pub fn xl_2(class: Class) -> Class {
  prefix("2xl", class)
}

pub fn max_sm(class: Class) -> Class {
  prefix("max-sm", class)
}

pub fn max_md(class: Class) -> Class {
  prefix("max-md", class)
}

pub fn max_lg(class: Class) -> Class {
  prefix("max-lg", class)
}

pub fn max_xl(class: Class) -> Class {
  prefix("max-xl", class)
}

pub fn max_xl_2(class: Class) -> Class {
  prefix("max-2xl", class)
}
