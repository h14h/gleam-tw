import gleeunit
import gleeunit/should
import tailwind
import tailwind/accessibility
import tailwind/animation
import tailwind/background
import tailwind/border
import tailwind/content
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
import tailwind/typography
import tailwind/variant

pub fn main() {
  gleeunit.main()
}

pub fn render_class_list_test() {
  tailwind.render([
    display.flex(),
    spacing.gap_4(),
    background.bg_red_500(),
    typography.text_center(),
  ])
  |> should.equal("flex gap-4 bg-red-500 text-center")
}

pub fn variants_wrap_class_atoms_test() {
  tailwind.render([
    variant.hover(background.bg_red_600()),
    variant.md(display.flex()),
    variant.dark(background.bg_slate_900()),
  ])
  |> should.equal("hover:bg-red-600 md:flex dark:bg-slate-900")
}

pub fn state_and_form_variants_wrap_class_atoms_test() {
  tailwind.render([
    variant.focus_visible(border.border_blue_500()),
    variant.checked(background.bg_blue_500()),
    variant.invalid(border.border_red_500()),
    variant.placeholder_shown(typography.text_slate_400()),
  ])
  |> should.equal(
    "focus-visible:border-blue-500 checked:bg-blue-500 invalid:border-red-500 placeholder-shown:text-slate-400",
  )
}

pub fn structural_and_pseudo_element_variants_wrap_class_atoms_test() {
  tailwind.render([
    variant.only(display.block()),
    variant.first_of_type(spacing.mt_0()),
    variant.before(tailwind.custom("content-['']")),
    variant.selection(background.bg_blue_200()),
  ])
  |> should.equal(
    "only:block first-of-type:mt-0 before:content-[''] selection:bg-blue-200",
  )
}

pub fn media_and_max_breakpoint_variants_wrap_class_atoms_test() {
  tailwind.render([
    variant.motion_reduce(tailwind.custom("animate-none")),
    variant.contrast_more(border.border_black()),
    variant.max_md(display.hidden()),
    variant.print(display.hidden()),
  ])
  |> should.equal(
    "motion-reduce:animate-none contrast-more:border-black max-md:hidden print:hidden",
  )
}

pub fn nested_variants_preserve_composition_order_test() {
  tailwind.render([
    variant.md(variant.hover(background.bg_red_600())),
    variant.dark(variant.focus(typography.text_white())),
  ])
  |> should.equal("md:hover:bg-red-600 dark:focus:text-white")
}

pub fn custom_classes_are_supported_test() {
  tailwind.render([tailwind.custom("prose"), tailwind.custom("w-[13px]")])
  |> should.equal("prose w-[13px]")
}

pub fn generated_display_preserves_existing_api_test() {
  tailwind.render([display.flex(), display.inline_block(), display.hidden()])
  |> should.equal("flex inline-block hidden")
}

pub fn generated_display_new_literals_test() {
  tailwind.render([display.flow_root(), display.table_row_group()])
  |> should.equal("flow-root table-row-group")
}

pub fn generated_position_literals_and_tokens_test() {
  tailwind.render([
    position.static_(),
    position.absolute(),
    position.sticky(),
    position.inset_0(),
    position.inset_x_1_over_2(),
    position.negative_top_4(),
    position.z_auto(),
  ])
  |> should.equal("static absolute sticky inset-0 inset-x-1/2 -top-4 z-auto")
}

pub fn generated_interactivity_literals_and_tokens_test() {
  tailwind.render([
    interactivity.pointer_events_none(),
    interactivity.cursor_zoom_in(),
    interactivity.resize_x(),
    interactivity.select_none(),
    interactivity.touch_pinch_zoom(),
    interactivity.scroll_smooth(),
    interactivity.snap_align_none(),
    interactivity.overscroll_y_contain(),
    interactivity.will_change_transform(),
  ])
  |> should.equal(
    "pointer-events-none cursor-zoom-in resize-x select-none touch-pinch-zoom scroll-smooth snap-align-none overscroll-y-contain will-change-transform",
  )
}

pub fn generated_accessibility_test() {
  tailwind.render([
    accessibility.sr_only(),
    accessibility.not_sr_only(),
    accessibility.forced_color_adjust_none(),
  ])
  |> should.equal("sr-only not-sr-only forced-color-adjust-none")
}

pub fn generated_spacing_decimal_token_test() {
  tailwind.render([spacing.p_3_5()])
  |> should.equal("p-3.5")
}

pub fn generated_spacing_directional_test() {
  tailwind.render([spacing.pl_10()])
  |> should.equal("pl-10")
}

pub fn generated_spacing_axis_gap_test() {
  tailwind.render([spacing.gap_x_6()])
  |> should.equal("gap-x-6")
}

pub fn generated_spacing_space_y_test() {
  tailwind.render([spacing.space_y_4()])
  |> should.equal("space-y-4")
}

pub fn generated_spacing_mx_auto_test() {
  tailwind.render([spacing.mx_auto()])
  |> should.equal("mx-auto")
}

pub fn generated_spacing_negative_margin_test() {
  tailwind.render([spacing.negative_mt_4()])
  |> should.equal("-mt-4")
}

pub fn generated_layout_preserved_width_test() {
  tailwind.render([layout.w_full()])
  |> should.equal("w-full")
}

pub fn generated_layout_slash_fraction_test() {
  tailwind.render([layout.w_1_over_2(), layout.w_1_over_5()])
  |> should.equal("w-1/2 w-1/5")
}

pub fn generated_layout_viewport_height_test() {
  tailwind.render([layout.h_dvh()])
  |> should.equal("h-dvh")
}

pub fn generated_layout_preserved_min_height_test() {
  tailwind.render([layout.min_h_screen()])
  |> should.equal("min-h-screen")
}

pub fn generated_layout_preserved_numeric_token_test() {
  tailwind.render([layout.max_w_2xl()])
  |> should.equal("max-w-2xl")
}

pub fn generated_layout_overflow_axis_test() {
  tailwind.render([layout.overflow_x_auto()])
  |> should.equal("overflow-x-auto")
}

pub fn generated_layout_container_test() {
  tailwind.render([layout.container()])
  |> should.equal("container")
}

pub fn generated_layout_float_and_clear_test() {
  tailwind.render([
    layout.float_start(),
    layout.clear_both(),
    layout.clear_none(),
  ])
  |> should.equal("float-start clear-both clear-none")
}

pub fn generated_layout_object_fit_and_position_test() {
  tailwind.render([
    layout.object_cover(),
    layout.object_scale_down(),
    layout.object_left_bottom(),
  ])
  |> should.equal("object-cover object-scale-down object-left-bottom")
}

pub fn generated_layout_box_sizing_and_isolation_test() {
  tailwind.render([
    layout.box_border(),
    layout.box_content(),
    layout.isolate(),
    layout.isolation_auto(),
  ])
  |> should.equal("box-border box-content isolate isolation-auto")
}

pub fn generated_layout_aspect_and_columns_test() {
  tailwind.render([
    layout.aspect_video(),
    layout.aspect_square(),
    layout.columns_3xs(),
    layout.columns_12(),
    layout.columns_auto(),
  ])
  |> should.equal(
    "aspect-video aspect-square columns-3xs columns-12 columns-auto",
  )
}

pub fn generated_flex_preserves_existing_api_test() {
  tailwind.render([
    flex.flex_row(),
    flex.items_center(),
    flex.justify_between(),
    flex.grow(),
  ])
  |> should.equal("flex-row items-center justify-between grow")
}

pub fn generated_flex_alignment_helpers_test() {
  tailwind.render([
    flex.flex_row_reverse(),
    flex.content_evenly(),
    flex.self_baseline(),
    flex.place_items_stretch(),
  ])
  |> should.equal(
    "flex-row-reverse content-evenly self-baseline place-items-stretch",
  )
}

pub fn generated_flex_order_helpers_test() {
  tailwind.render([flex.flex_1(), flex.order_first(), flex.negative_order_2()])
  |> should.equal("flex-1 order-first -order-2")
}

pub fn generated_grid_template_and_placement_test() {
  tailwind.render([
    grid.grid_cols_12(),
    grid.grid_cols_subgrid(),
    grid.col_span_full(),
    grid.col_start_13(),
    grid.row_span_6(),
    grid.row_end_auto(),
    grid.grid_flow_col_dense(),
  ])
  |> should.equal(
    "grid-cols-12 grid-cols-subgrid col-span-full col-start-13 row-span-6 row-end-auto grid-flow-col-dense",
  )
}

pub fn generated_background_special_color_test() {
  tailwind.render([background.bg_inherit()])
  |> should.equal("bg-inherit")
}

pub fn generated_background_default_color_shade_test() {
  tailwind.render([background.bg_zinc_950()])
  |> should.equal("bg-zinc-950")
}

pub fn generated_typography_preserved_helpers_test() {
  tailwind.render([
    typography.text_center(),
    typography.text_2xl(),
    typography.font_bold(),
    typography.underline(),
    typography.no_underline(),
  ])
  |> should.equal("text-center text-2xl font-bold underline no-underline")
}

pub fn generated_typography_numeric_font_size_test() {
  tailwind.render([typography.text_9xl()])
  |> should.equal("text-9xl")
}

pub fn generated_typography_hyphenated_literal_test() {
  tailwind.render([typography.not_italic(), typography.line_through()])
  |> should.equal("not-italic line-through")
}

pub fn generated_typography_grouped_prefix_test() {
  tailwind.render([
    typography.leading_relaxed(),
    typography.tracking_widest(),
    typography.whitespace_pre_wrap(),
  ])
  |> should.equal("leading-relaxed tracking-widest whitespace-pre-wrap")
}

pub fn generated_typography_vertical_align_test() {
  tailwind.render([typography.align_text_bottom()])
  |> should.equal("align-text-bottom")
}

pub fn generated_typography_special_color_test() {
  tailwind.render([typography.text_current()])
  |> should.equal("text-current")
}

pub fn generated_typography_default_color_shade_test() {
  tailwind.render([typography.text_emerald_600()])
  |> should.equal("text-emerald-600")
}

pub fn generated_effects_preserved_helpers_test() {
  tailwind.render([effect.shadow(), effect.shadow_lg(), effect.opacity_75()])
  |> should.equal("shadow shadow-lg opacity-75")
}

pub fn generated_effects_new_helpers_test() {
  tailwind.render([
    effect.shadow_2xs(),
    effect.shadow_inner(),
    effect.opacity_95(),
    effect.mix_blend_plus_lighter(),
    effect.bg_blend_color_dodge(),
  ])
  |> should.equal(
    "shadow-2xs shadow-inner opacity-95 mix-blend-plus-lighter bg-blend-color-dodge",
  )
}

pub fn generated_border_preserved_non_color_helpers_test() {
  tailwind.render([border.border(), border.border_2(), border.rounded_lg()])
  |> should.equal("border border-2 rounded-lg")
}

pub fn generated_border_new_non_color_helpers_test() {
  tailwind.render([
    border.border_x(),
    border.border_t_4(),
    border.border_dashed(),
    border.rounded_2xl(),
    border.rounded_t_full(),
    border.rounded_ss_lg(),
  ])
  |> should.equal(
    "border-x border-t-4 border-dashed rounded-2xl rounded-t-full rounded-ss-lg",
  )
}

pub fn generated_border_special_color_test() {
  tailwind.render([border.border_transparent()])
  |> should.equal("border-transparent")
}

pub fn generated_border_default_color_shade_test() {
  tailwind.render([border.border_rose_300()])
  |> should.equal("border-rose-300")
}

pub fn mixed_module_non_color_helpers_still_work_test() {
  tailwind.render([
    typography.text_xl(),
    typography.font_semibold(),
    typography.underline(),
    border.border_2(),
    border.rounded_lg(),
  ])
  |> should.equal("text-xl font-semibold underline border-2 rounded-lg")
}

pub fn generated_motion_helpers_test() {
  tailwind.render([
    transition.transition_colors(),
    transition.duration_300(),
    transition.ease_in_out(),
    animation.animate_spin(),
    transform.transform_gpu(),
    transform.origin_top_right(),
  ])
  |> should.equal(
    "transition-colors duration-300 ease-in-out animate-spin transform-gpu origin-top-right",
  )
}

pub fn motion_helpers_compose_with_variants_test() {
  tailwind.render([
    variant.motion_safe(animation.animate_spin()),
    variant.hover(transition.duration_300()),
    variant.md(transform.origin_center()),
  ])
  |> should.equal(
    "motion-safe:animate-spin hover:duration-300 md:origin-center",
  )
}

pub fn expressive_visual_utilities_slice_test() {
  tailwind.render([
    background.bg_linear_to_r(),
    background.from_blue_500(),
    background.via_transparent(),
    background.to_emerald_600(),
  ])
  |> should.equal("bg-linear-to-r from-blue-500 via-transparent to-emerald-600")
}

pub fn ring_utilities_slice_test() {
  tailwind.render([
    ring.ring(),
    ring.ring_2(),
    ring.ring_red_500(),
    ring.ring_offset_2(),
    ring.ring_offset_white(),
  ])
  |> should.equal("ring ring-2 ring-red-500 ring-offset-2 ring-offset-white")
}

pub fn blur_and_numeric_transform_utilities_slice_test() {
  tailwind.render([
    effect.blur_sm(),
    effect.backdrop_blur_lg(),
    transform.rotate_45(),
    transform.negative_translate_y_4(),
    transform.scale_105(),
    transform.negative_skew_x_6(),
  ])
  |> should.equal(
    "blur-sm backdrop-blur-lg rotate-45 -translate-y-4 scale-105 -skew-x-6",
  )
}

pub fn content_none_variant_slice_test() {
  tailwind.render([
    variant.before(content.content_none()),
    variant.after(content.content_none()),
  ])
  |> should.equal("before:content-none after:content-none")
}
