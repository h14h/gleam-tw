import gleam/list
import gleam/string
import lustre
import lustre/attribute
import lustre/element.{type Element}
import lustre/element/html
import lustre/event
import tailwind
import tailwind/background as bg
import tailwind/border
import tailwind/display
import tailwind/effect
import tailwind/flex
import tailwind/grid
import tailwind/interactivity
import tailwind/layout
import tailwind/position
import tailwind/ring
import tailwind/spacing
import tailwind/transform
import tailwind/transition
import tailwind/typography as type_
import tailwind/variant

type Todo {
  Todo(id: Int, label: String, done: Bool)
}

type Design {
  CleanSlate
  MidnightNeon
  WarmPaper
  GardenBento
  CandyPop
}

type Model {
  Model(input: String, todos: List(Todo), next_id: Int, design: Design)
}

type Msg {
  InputChanged(String)
  AddTodo
  ToggleTodo(Int)
  RemoveTodo(Int)
  SelectDesign(Design)
}

type Styles {
  Styles(
    page: List(tailwind.Class),
    shell: List(tailwind.Class),
    accent_blob: List(tailwind.Class),
    header: List(tailwind.Class),
    form_wrap: List(tailwind.Class),
    eyebrow: List(tailwind.Class),
    title: List(tailwind.Class),
    subtitle: List(tailwind.Class),
    selector: List(tailwind.Class),
    selected_tab: List(tailwind.Class),
    tab: List(tailwind.Class),
    form: List(tailwind.Class),
    input: List(tailwind.Class),
    button: List(tailwind.Class),
    empty: List(tailwind.Class),
    list: List(tailwind.Class),
    item: List(tailwind.Class),
    label: List(tailwind.Class),
    done_text: List(tailwind.Class),
    todo_text: List(tailwind.Class),
    remove: List(tailwind.Class),
  )
}

pub fn main() {
  let app = lustre.simple(init: init, update: update, view: view)

  let assert Ok(_) = lustre.start(app, "#app", Nil)
  Nil
}

fn init(_flags) -> Model {
  Model(
    input: "",
    todos: [
      Todo(id: 1, label: "Try the typed Tailwind helpers", done: False),
      Todo(id: 2, label: "Build a Lustre frontend", done: True),
    ],
    next_id: 3,
    design: CleanSlate,
  )
}

fn update(model: Model, msg: Msg) -> Model {
  case msg {
    InputChanged(value) -> Model(..model, input: value)
    AddTodo -> {
      let label = string.trim(model.input)
      case label == "" {
        True -> model
        False ->
          Model(
            ..model,
            input: "",
            todos: list.append(model.todos, [
              Todo(id: model.next_id, label: label, done: False),
            ]),
            next_id: model.next_id + 1,
          )
      }
    }
    ToggleTodo(id) ->
      Model(
        ..model,
        todos: list.map(model.todos, fn(item) {
          case item.id == id {
            True -> Todo(..item, done: !item.done)
            False -> item
          }
        }),
      )
    RemoveTodo(id) ->
      Model(
        ..model,
        todos: list.filter(model.todos, fn(item) { item.id != id }),
      )
    SelectDesign(design) -> Model(..model, design: design)
  }
}

fn view(model: Model) -> Element(Msg) {
  let styles = design_styles(model.design)

  html.div([class(styles.page)], [
    html.main([class(styles.shell)], [
      html.div(
        [
          attribute.aria_hidden(True),
          class(styles.accent_blob),
        ],
        [],
      ),
      design_selector(model.design, styles),
      html.header([class(styles.header)], [
        html.p([class(styles.eyebrow)], [
          element.text("Typed Tailwind showcase"),
        ]),
        html.h1([class(styles.title)], [element.text("Lustre todo list")]),
        html.p([class(styles.subtitle)], [
          element.text("Switch between five designs without losing your todos."),
        ]),
      ]),
      html.div([class(styles.form_wrap)], [todo_form(model, styles)]),
      todo_list(model.todos, styles),
    ]),
  ])
}

fn design_selector(selected: Design, styles: Styles) -> Element(Msg) {
  html.nav(
    [attribute.aria_label("Todo design choices"), class(styles.selector)],
    list.map(designs(), fn(design) {
      let is_selected = design == selected
      html.button(
        [
          attribute.type_("button"),
          attribute.aria_current(case is_selected {
            True -> "page"
            False -> "false"
          }),
          event.on_click(SelectDesign(design)),
          class(case is_selected {
            True -> styles.selected_tab
            False -> styles.tab
          }),
        ],
        [element.text(design_name(design))],
      )
    }),
  )
}

fn todo_form(model: Model, styles: Styles) -> Element(Msg) {
  html.form([event.on_submit(fn(_) { AddTodo }), class(styles.form)], [
    html.input([
      attribute.type_("text"),
      attribute.placeholder("Add a todo"),
      attribute.value(model.input),
      event.on_input(InputChanged),
      class(styles.input),
    ]),
    html.button([attribute.type_("submit"), class(styles.button)], [
      element.text("Add"),
    ]),
  ])
}

fn todo_list(todos: List(Todo), styles: Styles) -> Element(Msg) {
  case todos {
    [] -> html.p([class(styles.empty)], [element.text("No todos yet.")])
    _ -> html.ul([class(styles.list)], list.map(todos, todo_item(_, styles)))
  }
}

fn todo_item(item: Todo, styles: Styles) -> Element(Msg) {
  html.li([class(styles.item)], [
    html.label([class(styles.label)], [
      html.input([
        attribute.type_("checkbox"),
        attribute.checked(item.done),
        event.on_check(fn(_) { ToggleTodo(item.id) }),
      ]),
      html.span(
        [
          class(case item.done {
            True -> styles.done_text
            False -> styles.todo_text
          }),
        ],
        [element.text(item.label)],
      ),
    ]),
    html.button([event.on_click(RemoveTodo(item.id)), class(styles.remove)], [
      element.text("Remove"),
    ]),
  ])
}

fn designs() -> List(Design) {
  [CleanSlate, MidnightNeon, WarmPaper, GardenBento, CandyPop]
}

fn design_name(design: Design) -> String {
  case design {
    CleanSlate -> "Clean Slate"
    MidnightNeon -> "Midnight Neon"
    WarmPaper -> "Warm Paper"
    GardenBento -> "Garden Bento"
    CandyPop -> "Candy Pop"
  }
}

fn base_page() -> List(tailwind.Class) {
  [layout.min_h_screen(), spacing.p_4(), variant.md(spacing.p_8())]
}

fn base_shell() -> List(tailwind.Class) {
  [
    position.relative(),
    layout.overflow_hidden(),
    layout.max_w_3xl(),
    spacing.m_auto(),
    spacing.p_6(),
    variant.md(spacing.p_8()),
  ]
}

fn base_selector() -> List(tailwind.Class) {
  [
    position.relative(),
    position.z_10(),
    display.flex(),
    flex.flex_wrap(),
    spacing.gap_2(),
    spacing.mb_6(),
  ]
}

fn base_tab() -> List(tailwind.Class) {
  [
    border.border(),
    border.rounded_full(),
    spacing.px_3(),
    spacing.py_1_5(),
    type_.text_sm(),
    type_.font_semibold(),
    transition.transition_colors(),
  ]
}

fn base_form() -> List(tailwind.Class) {
  [
    display.flex(),
    flex.flex_col(),
    spacing.gap_3(),
    variant.md(flex.flex_row()),
  ]
}

fn base_input() -> List(tailwind.Class) {
  [
    border.border(),
    flex.grow(),
    layout.w_full(),
    spacing.px_4(),
    spacing.py_3(),
    type_.text_base(),
  ]
}

fn base_button() -> List(tailwind.Class) {
  [
    border.border(),
    spacing.px_5(),
    spacing.py_3(),
    type_.font_bold(),
    transition.transition_colors(),
  ]
}

fn base_list() -> List(tailwind.Class) {
  [
    position.relative(),
    position.z_10(),
    display.flex(),
    flex.flex_col(),
    spacing.gap_3(),
  ]
}

fn base_item() -> List(tailwind.Class) {
  [
    display.flex(),
    flex.items_center(),
    flex.justify_between(),
    spacing.gap_4(),
    spacing.p_4(),
  ]
}

fn base_label() -> List(tailwind.Class) {
  [display.flex(), flex.items_center(), spacing.gap_3(), flex.grow()]
}

fn base_remove() -> List(tailwind.Class) {
  [
    border.rounded_full(),
    spacing.px_3(),
    spacing.py_1_5(),
    type_.text_sm(),
    type_.font_semibold(),
    transition.transition_colors(),
  ]
}

fn design_styles(design: Design) -> Styles {
  case design {
    CleanSlate ->
      Styles(
        page: list.append(base_page(), [
          bg.bg_linear_to_br(),
          bg.from_slate_50(),
          bg.via_blue_50(),
          bg.to_sky_100(),
        ]),
        shell: list.append(base_shell(), [
          bg.bg_white(),
          border.border(),
          border.border_slate_200(),
          border.rounded_2xl(),
          effect.shadow_2xl(),
          effect.backdrop_blur_lg(),
          ring.ring_1(),
          ring.ring_slate_200(),
        ]),
        accent_blob: [
          position.absolute(),
          position.negative_top_10(),
          position.right_8(),
          bg.bg_linear_to_br(),
          bg.from_blue_200(),
          bg.via_sky_200(),
          bg.to_transparent(),
          border.rounded_full(),
          layout.w_64(),
          layout.h_64(),
          effect.blur_3xl(),
          effect.opacity_60(),
          interactivity.pointer_events_none(),
        ],
        header: [
          position.relative(),
          position.z_10(),
          bg.bg_white(),
          border.rounded_3xl(),
          spacing.p_5(),
          spacing.mb_6(),
          ring.ring_1(),
          ring.ring_slate_200(),
          effect.backdrop_blur_md(),
        ],
        form_wrap: [position.relative(), position.z_10(), spacing.mb_6()],
        eyebrow: [
          type_.text_sm(),
          type_.font_semibold(),
          type_.text_blue_600(),
          spacing.mb_2(),
        ],
        title: [
          type_.text_4xl(),
          type_.font_bold(),
          type_.text_slate_950(),
          spacing.mb_2(),
        ],
        subtitle: [type_.text_slate_600(), spacing.mb_6()],
        selector: base_selector(),
        selected_tab: list.append(base_tab(), [
          bg.bg_blue_600(),
          border.border_blue_600(),
          type_.text_white(),
        ]),
        tab: list.append(base_tab(), [
          bg.bg_white(),
          border.border_slate_300(),
          type_.text_slate_700(),
          variant.hover(bg.bg_slate_100()),
        ]),
        form: base_form(),
        input: list.append(base_input(), [
          bg.bg_white(),
          border.border_slate_300(),
          border.rounded_xl(),
          type_.text_slate_900(),
        ]),
        button: list.append(base_button(), [
          bg.bg_blue_600(),
          border.border_blue_600(),
          border.rounded_xl(),
          type_.text_white(),
          variant.hover(bg.bg_blue_700()),
        ]),
        empty: [
          bg.bg_slate_100(),
          border.rounded_xl(),
          spacing.p_6(),
          type_.text_center(),
          type_.text_slate_500(),
        ],
        list: base_list(),
        item: list.append(base_item(), [
          bg.bg_slate_100(),
          border.border(),
          border.border_slate_200(),
          border.rounded_xl(),
        ]),
        label: base_label(),
        done_text: [type_.text_slate_400(), type_.line_through()],
        todo_text: [type_.text_slate_900()],
        remove: list.append(base_remove(), [
          bg.bg_red_50(),
          type_.text_red_700(),
          variant.hover(bg.bg_red_100()),
        ]),
      )
    MidnightNeon ->
      Styles(
        page: list.append(base_page(), [
          bg.bg_linear_to_br(),
          bg.from_slate_950(),
          bg.via_indigo_950(),
          bg.to_violet_950(),
        ]),
        shell: list.append(base_shell(), [
          bg.bg_slate_900(),
          border.border_2(),
          border.border_violet_500(),
          border.rounded_3xl(),
          effect.shadow_2xl(),
          effect.backdrop_blur_md(),
          ring.ring_2(),
          ring.ring_cyan_400(),
        ]),
        accent_blob: [
          position.absolute(),
          position.top_8(),
          position.negative_right_8(),
          bg.bg_linear_to_r(),
          bg.from_cyan_400(),
          bg.via_violet_500(),
          bg.to_fuchsia_500(),
          border.rounded_full(),
          layout.w_72(),
          layout.h_20(),
          effect.blur_3xl(),
          effect.opacity_55(),
          transform.negative_rotate_1(),
          interactivity.pointer_events_none(),
        ],
        header: [
          position.relative(),
          position.z_10(),
          bg.bg_slate_950(),
          border.border_2(),
          border.border_cyan_700(),
          border.rounded_2xl(),
          spacing.p_5(),
          spacing.mb_6(),
          ring.ring_2(),
          ring.ring_violet_500(),
          transform.negative_rotate_1(),
        ],
        form_wrap: [
          position.relative(),
          position.z_10(),
          spacing.mb_6(),
          transform.rotate_1(),
        ],
        eyebrow: [
          type_.text_sm(),
          type_.font_semibold(),
          type_.text_cyan_300(),
          spacing.mb_2(),
        ],
        title: [
          type_.text_4xl(),
          type_.font_black(),
          type_.text_white(),
          spacing.mb_2(),
        ],
        subtitle: [type_.text_violet_200(), spacing.mb_6()],
        selector: base_selector(),
        selected_tab: list.append(base_tab(), [
          bg.bg_linear_to_r(),
          bg.from_cyan_400(),
          bg.via_violet_400(),
          bg.to_fuchsia_400(),
          border.border_cyan_400(),
          type_.text_slate_950(),
        ]),
        tab: list.append(base_tab(), [
          bg.bg_slate_800(),
          border.border_violet_400(),
          type_.text_violet_100(),
          variant.hover(bg.bg_violet_900()),
        ]),
        form: base_form(),
        input: list.append(base_input(), [
          bg.bg_slate_950(),
          border.border_2(),
          border.border_violet_500(),
          border.rounded_2xl(),
          effect.shadow_inner(),
          type_.text_white(),
        ]),
        button: list.append(base_button(), [
          bg.bg_linear_to_r(),
          bg.from_violet_500(),
          bg.via_fuchsia_500(),
          bg.to_cyan_500(),
          border.border_violet_400(),
          variant.hover(transform.scale_105()),
          border.rounded_2xl(),
          type_.text_white(),
          variant.hover(bg.bg_cyan_500()),
        ]),
        empty: [
          bg.bg_slate_800(),
          border.border(),
          border.border_violet_500(),
          border.rounded_2xl(),
          spacing.p_6(),
          type_.text_center(),
          type_.text_cyan_200(),
        ],
        list: [
          position.relative(),
          position.z_10(),
          bg.bg_slate_950(),
          border.border_2(),
          border.border_cyan_700(),
          border.rounded_2xl(),
          spacing.p_3(),
          display.flex(),
          flex.flex_col(),
          spacing.gap_2(),
          effect.shadow_inner(),
        ],
        item: list.append(base_item(), [
          bg.bg_slate_800(),
          border.border_l_4(),
          border.border_cyan_400(),
          border.rounded_lg(),
          type_.font_mono(),
        ]),
        label: base_label(),
        done_text: [type_.text_violet_400(), type_.line_through()],
        todo_text: [type_.text_cyan_50()],
        remove: list.append(base_remove(), [
          bg.bg_fuchsia_600(),
          type_.text_white(),
          variant.hover(bg.bg_fuchsia_500()),
        ]),
      )
    WarmPaper ->
      Styles(
        page: list.append(base_page(), [
          bg.bg_linear_to_br(),
          bg.from_amber_50(),
          bg.via_yellow_50(),
          bg.to_stone_100(),
        ]),
        shell: list.append(base_shell(), [
          bg.bg_yellow_50(),
          border.border_2(),
          border.border_amber_200(),
          border.rounded_lg(),
          effect.shadow_md(),
          ring.ring_1(),
          ring.ring_amber_200(),
          transform.negative_rotate_1(),
        ]),
        accent_blob: [
          position.absolute(),
          position.top_6(),
          position.left_6(),
          bg.bg_linear_to_br(),
          bg.from_amber_200(),
          bg.via_yellow_100(),
          bg.to_stone_50(),
          border.rounded_lg(),
          layout.w_48(),
          layout.h_16(),
          transform.rotate_2(),
          effect.opacity_80(),
          interactivity.pointer_events_none(),
        ],
        header: [
          position.relative(),
          position.z_10(),
          bg.bg_yellow_100(),
          border.border_2(),
          border.border_dashed(),
          border.border_amber_300(),
          border.rounded_lg(),
          spacing.p_5(),
          spacing.mb_6(),
          ring.ring_1(),
          ring.ring_amber_200(),
        ],
        form_wrap: [
          position.relative(),
          position.z_10(),
          bg.bg_amber_100(),
          border.border(),
          border.border_amber_200(),
          border.rounded_lg(),
          spacing.p_4(),
          spacing.mb_6(),
          transform.rotate_1(),
        ],
        eyebrow: [
          type_.text_sm(),
          type_.font_semibold(),
          type_.text_amber_700(),
          spacing.mb_2(),
        ],
        title: [
          type_.font_serif(),
          type_.text_4xl(),
          type_.font_bold(),
          type_.text_stone_900(),
          spacing.mb_2(),
        ],
        subtitle: [type_.text_stone_600(), spacing.mb_6()],
        selector: base_selector(),
        selected_tab: list.append(base_tab(), [
          bg.bg_amber_600(),
          border.border_amber_700(),
          type_.text_white(),
        ]),
        tab: list.append(base_tab(), [
          bg.bg_yellow_100(),
          border.border_amber_300(),
          type_.text_stone_700(),
          variant.hover(bg.bg_amber_100()),
        ]),
        form: base_form(),
        input: list.append(base_input(), [
          bg.bg_white(),
          border.border_amber_300(),
          border.rounded_lg(),
          type_.text_stone_900(),
        ]),
        button: list.append(base_button(), [
          bg.bg_amber_600(),
          border.border_amber_700(),
          border.rounded_lg(),
          type_.text_white(),
          variant.hover(bg.bg_amber_700()),
        ]),
        empty: [
          bg.bg_amber_100(),
          border.border(),
          border.border_amber_200(),
          border.rounded_lg(),
          spacing.p_6(),
          type_.text_center(),
          type_.text_stone_600(),
        ],
        list: base_list(),
        item: list.append(base_item(), [
          bg.bg_yellow_100(),
          border.border(),
          border.border_l_4(),
          border.border_dashed(),
          border.border_amber_300(),
          border.rounded_lg(),
        ]),
        label: base_label(),
        done_text: [type_.text_stone_400(), type_.line_through()],
        todo_text: [type_.text_stone_900()],
        remove: list.append(base_remove(), [
          bg.bg_orange_100(),
          type_.text_orange_800(),
          variant.hover(bg.bg_orange_200()),
        ]),
      )
    GardenBento ->
      Styles(
        page: list.append(base_page(), [
          bg.bg_linear_to_br(),
          bg.from_emerald_50(),
          bg.via_teal_50(),
          bg.to_lime_100(),
        ]),
        shell: list.append(base_shell(), [
          bg.bg_teal_50(),
          border.border(),
          border.border_emerald_200(),
          border.rounded_3xl(),
          effect.shadow_xl(),
          ring.ring_1(),
          ring.ring_emerald_100(),
        ]),
        accent_blob: [
          position.absolute(),
          position.negative_top_6(),
          position.left_12(),
          bg.bg_linear_to_br(),
          bg.from_lime_200(),
          bg.via_emerald_200(),
          bg.to_teal_200(),
          border.rounded_full(),
          layout.w_56(),
          layout.h_24(),
          effect.blur_2xl(),
          effect.opacity_70(),
          interactivity.pointer_events_none(),
        ],
        header: [
          position.relative(),
          position.z_10(),
          bg.bg_linear_to_br(),
          bg.from_emerald_100(),
          bg.via_teal_50(),
          bg.to_lime_100(),
          border.rounded_3xl(),
          spacing.p_5(),
          spacing.mb_6(),
          ring.ring_1(),
          ring.ring_emerald_100(),
        ],
        form_wrap: [
          position.relative(),
          position.z_10(),
          bg.bg_white(),
          border.rounded_3xl(),
          spacing.p_4(),
          spacing.mb_6(),
          ring.ring_1(),
          ring.ring_teal_100(),
        ],
        eyebrow: [
          type_.text_sm(),
          type_.font_semibold(),
          type_.text_emerald_700(),
          spacing.mb_2(),
        ],
        title: [
          type_.text_4xl(),
          type_.font_black(),
          type_.text_emerald_950(),
          spacing.mb_2(),
        ],
        subtitle: [type_.text_teal_700(), spacing.mb_6()],
        selector: base_selector(),
        selected_tab: list.append(base_tab(), [
          bg.bg_emerald_600(),
          border.border_emerald_600(),
          type_.text_white(),
        ]),
        tab: list.append(base_tab(), [
          bg.bg_white(),
          border.border_emerald_200(),
          type_.text_emerald_800(),
          variant.hover(bg.bg_emerald_100()),
        ]),
        form: base_form(),
        input: list.append(base_input(), [
          bg.bg_white(),
          border.border_teal_200(),
          border.rounded_full(),
          type_.text_emerald_950(),
        ]),
        button: list.append(base_button(), [
          bg.bg_emerald_600(),
          border.border_emerald_600(),
          border.rounded_full(),
          type_.text_white(),
          variant.hover(bg.bg_teal_600()),
        ]),
        empty: [
          bg.bg_white(),
          border.border(),
          border.border_emerald_200(),
          border.rounded_3xl(),
          spacing.p_6(),
          type_.text_center(),
          type_.text_emerald_700(),
        ],
        list: [
          display.grid(),
          grid.grid_cols_1(),
          spacing.gap_3(),
          variant.md(grid.grid_cols_2()),
        ],
        item: list.append(base_item(), [
          bg.bg_white(),
          border.border_2(),
          border.border_emerald_100(),
          border.rounded_3xl(),
          effect.shadow_sm(),
          spacing.p_5(),
        ]),
        label: base_label(),
        done_text: [type_.text_teal_400(), type_.line_through()],
        todo_text: [type_.text_emerald_950()],
        remove: list.append(base_remove(), [
          bg.bg_teal_100(),
          type_.text_teal_800(),
          variant.hover(bg.bg_teal_200()),
        ]),
      )
    CandyPop ->
      Styles(
        page: list.append(base_page(), [
          bg.bg_linear_to_br(),
          bg.from_pink_100(),
          bg.via_fuchsia_100(),
          bg.to_rose_100(),
        ]),
        shell: list.append(base_shell(), [
          bg.bg_rose_50(),
          border.border_4(),
          border.border_white(),
          border.rounded_4xl(),
          effect.shadow_2xl(),
          ring.ring_4(),
          ring.ring_pink_200(),
          transform.rotate_1(),
        ]),
        accent_blob: [
          position.absolute(),
          position.top_4(),
          position.right_4(),
          bg.bg_linear_to_r(),
          bg.from_pink_300(),
          bg.via_fuchsia_300(),
          bg.to_rose_300(),
          border.rounded_full(),
          layout.w_64(),
          layout.h_24(),
          effect.blur_xl(),
          effect.opacity_85(),
          transform.negative_rotate_2(),
          interactivity.pointer_events_none(),
        ],
        header: [
          position.relative(),
          position.z_10(),
          bg.bg_white(),
          border.border_4(),
          border.border_pink_200(),
          border.rounded_4xl(),
          spacing.p_5(),
          spacing.mb_6(),
          ring.ring_4(),
          ring.ring_white(),
          transform.negative_rotate_1(),
        ],
        form_wrap: [
          position.relative(),
          position.z_10(),
          bg.bg_pink_50(),
          border.border_4(),
          border.border_white(),
          border.rounded_4xl(),
          spacing.p_4(),
          spacing.mb_6(),
          ring.ring_4(),
          ring.ring_rose_200(),
        ],
        eyebrow: [
          type_.text_sm(),
          type_.font_black(),
          type_.uppercase(),
          type_.text_fuchsia_600(),
          spacing.mb_2(),
        ],
        title: [
          type_.text_5xl(),
          type_.font_black(),
          type_.text_rose_600(),
          spacing.mb_2(),
        ],
        subtitle: [type_.text_pink_700(), spacing.mb_6()],
        selector: base_selector(),
        selected_tab: list.append(base_tab(), [
          bg.bg_linear_to_r(),
          bg.from_fuchsia_500(),
          bg.via_pink_500(),
          bg.to_rose_500(),
          border.border_fuchsia_600(),
          type_.text_white(),
        ]),
        tab: list.append(base_tab(), [
          bg.bg_white(),
          border.border_pink_300(),
          type_.text_pink_700(),
          variant.hover(bg.bg_pink_200()),
        ]),
        form: base_form(),
        input: list.append(base_input(), [
          bg.bg_white(),
          border.border_pink_300(),
          border.rounded_3xl(),
          type_.text_rose_950(),
        ]),
        button: list.append(base_button(), [
          bg.bg_linear_to_r(),
          bg.from_rose_500(),
          bg.via_pink_500(),
          bg.to_fuchsia_500(),
          border.border_rose_500(),
          variant.hover(transform.scale_105()),
          border.rounded_3xl(),
          type_.text_white(),
          variant.hover(bg.bg_fuchsia_500()),
        ]),
        empty: [
          bg.bg_white(),
          border.border_2(),
          border.border_pink_200(),
          border.rounded_3xl(),
          spacing.p_6(),
          type_.text_center(),
          type_.text_pink_600(),
        ],
        list: base_list(),
        item: list.append(base_item(), [
          bg.bg_white(),
          border.border_4(),
          border.border_pink_200(),
          border.rounded_4xl(),
          effect.shadow_md(),
          transform.negative_rotate_1(),
          variant.hover(transform.scale_105()),
        ]),
        label: base_label(),
        done_text: [type_.text_pink_300(), type_.line_through()],
        todo_text: [type_.text_rose_950()],
        remove: list.append(base_remove(), [
          bg.bg_fuchsia_100(),
          type_.text_fuchsia_800(),
          variant.hover(bg.bg_fuchsia_200()),
        ]),
      )
  }
}

fn class(classes: List(tailwind.Class)) -> attribute.Attribute(msg) {
  attribute.class(tailwind.render(classes))
}
