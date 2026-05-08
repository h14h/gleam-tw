#!/usr/bin/env python3
"""Generate Gleam Tailwind utility modules from checked-in manifests."""

from __future__ import annotations

import argparse
import json
import sys
from dataclasses import dataclass
from pathlib import Path
from typing import Callable

ROOT = Path(__file__).resolve().parent.parent
MANIFEST_DIR = ROOT / "priv" / "tailwind_utilities"
SPACING_MANIFEST = MANIFEST_DIR / "spacing.json"
COLORS_MANIFEST = MANIFEST_DIR / "colors.json"
LAYOUT_MANIFEST = MANIFEST_DIR / "layout.json"
FLEX_GRID_MANIFEST = MANIFEST_DIR / "flex_grid.json"
TYPOGRAPHY_MANIFEST = MANIFEST_DIR / "typography.json"
EFFECTS_BORDERS_MANIFEST = MANIFEST_DIR / "effects_borders.json"
DISPLAY_POSITION_INTERACTIVITY_ACCESSIBILITY_MANIFEST = MANIFEST_DIR / "display_position_interactivity_accessibility.json"
MOTION_MANIFEST = MANIFEST_DIR / "motion.json"
VISUAL_DESIGN_MANIFEST = MANIFEST_DIR / "visual_design.json"
TOKENS_MANIFEST = MANIFEST_DIR / "tokens.json"
GLEAM_KEYWORDS = {"static"}
COLOR_BEGIN_MARKER = "// BEGIN GENERATED COLOR UTILITIES"
COLOR_END_MARKER = "// END GENERATED COLOR UTILITIES"
TYPOGRAPHY_BEGIN_MARKER = "// BEGIN GENERATED TYPOGRAPHY UTILITIES"
TYPOGRAPHY_END_MARKER = "// END GENERATED TYPOGRAPHY UTILITIES"
BORDER_NON_COLOR_BEGIN_MARKER = "// BEGIN GENERATED BORDER UTILITIES"
BORDER_NON_COLOR_END_MARKER = "// END GENERATED BORDER UTILITIES"
BACKGROUND_GRADIENT_BEGIN_MARKER = "// BEGIN GENERATED BACKGROUND GRADIENT UTILITIES"
BACKGROUND_GRADIENT_END_MARKER = "// END GENERATED BACKGROUND GRADIENT UTILITIES"


@dataclass(frozen=True)
class Utility:
    function_name: str
    class_name: str


@dataclass(frozen=True)
class FullModuleJob:
    manifest_path: Path
    manifest: dict
    output: str
    utilities: list[Utility]


def function_name_for(class_name: str) -> str:
    name = class_name
    if name.startswith("-"):
        name = "negative_" + name[1:]
    name = name.replace("/", "_over_").replace("-", "_").replace(".", "_")
    if name in GLEAM_KEYWORDS:
        return f"{name}_"
    return name


def utility(prefix: str, token: str, negative: bool = False) -> Utility:
    class_name = f"{prefix}-{token}"
    if negative:
        class_name = f"-{class_name}"
    return Utility(function_name_for(class_name), class_name)


def load_json(path: Path) -> dict:
    with path.open(encoding="utf-8") as manifest_file:
        return json.load(manifest_file)


def load_token_sets(path: Path = TOKENS_MANIFEST) -> dict[str, list[str]]:
    if not path.exists():
        return {}
    token_sets = load_json(path)
    return {name: list(tokens) for name, tokens in token_sets.items()}


def expand_tokens(spec, token_sets: dict[str, list[str]]) -> list[str]:
    if isinstance(spec, list):
        return list(spec)
    if isinstance(spec, dict):
        tokens: list[str] = []
        for key, value in spec.items():
            if key == "token_sets":
                for set_name in value:
                    if set_name not in token_sets:
                        raise ValueError(f"unknown token set: {set_name}")
                    tokens.extend(token_sets[set_name])
            elif key == "tokens":
                tokens.extend(value)
            else:
                raise ValueError(f"unknown token specification key: {key}")
        return tokens
    raise ValueError(f"invalid token specification: {spec!r}")


def generate_spacing_utilities(manifest: dict, token_sets: dict[str, list[str]] | None = None) -> list[Utility]:
    token_sets = token_sets or {}
    scale = expand_tokens(manifest["scale"], token_sets)
    utilities: list[Utility] = []
    for group in manifest["groups"]:
        prefix = group["prefix"]
        for token in scale:
            utilities.append(utility(prefix, token))
        if group.get("auto", False):
            utilities.append(utility(prefix, "auto"))
        if group.get("negative", False):
            for token in scale:
                if token != "0":
                    utilities.append(utility(prefix, token, negative=True))
    return utilities


def generate_color_utilities(manifest: dict, prefix: str) -> list[Utility]:
    utilities: list[Utility] = []
    for token in manifest["special"]:
        utilities.append(utility(prefix, token))
    for family, shades in manifest["families"].items():
        for shade in shades:
            utilities.append(utility(prefix, f"{family}-{shade}"))
    return utilities


def generate_grouped_utilities(manifest: dict, token_sets: dict[str, list[str]] | None = None) -> list[Utility]:
    token_sets = token_sets or {}
    utilities: list[Utility] = []
    for class_name in manifest.get("literals", []):
        utilities.append(Utility(function_name_for(class_name), class_name))
    for group in manifest["groups"]:
        prefix = group["prefix"]
        for token in expand_tokens(group["tokens"], token_sets):
            utilities.append(utility(prefix, token))
        for token in expand_tokens(group.get("negative_tokens", []), token_sets):
            utilities.append(utility(prefix, token, negative=True))
    return utilities


def check_duplicates(utilities: list[Utility]) -> None:
    seen: dict[str, str] = {}
    duplicates: list[str] = []
    for item in utilities:
        existing = seen.get(item.function_name)
        if existing is not None:
            duplicates.append(f"{item.function_name}: {existing!r} and {item.class_name!r}")
        seen[item.function_name] = item.class_name
    if duplicates:
        raise ValueError("duplicate generated function names:\n" + "\n".join(sorted(duplicates)))


def render_utilities(utilities: list[Utility]) -> str:
    lines: list[str] = []
    for item in utilities:
        lines.extend([f"pub fn {item.function_name}() -> Class {{", f'  custom("{item.class_name}")', "}", ""])
    return "\n".join(lines).rstrip() + "\n"


def render_module(manifest_path: Path, utilities: list[Utility]) -> str:
    relative_manifest = manifest_path.relative_to(ROOT)
    lines = [f"//// Generated from {relative_manifest}. Do not edit by hand.", "", "import tailwind/class.{type Class, custom}", "", render_utilities(utilities).rstrip()]
    return "\n".join(lines).rstrip() + "\n"


def render_marker_block(original: str, path: Path, manifest_path: Path, utilities: list[Utility], begin_marker: str, end_marker: str, label: str) -> str:
    begin_count = original.count(begin_marker)
    end_count = original.count(end_marker)
    if begin_count != 1 or end_count != 1:
        relative_path = path.relative_to(ROOT) if path.is_relative_to(ROOT) else path
        raise ValueError(f"expected exactly one generated {label} marker pair in {relative_path}; found begin={begin_count} end={end_count}")
    relative_manifest = manifest_path.relative_to(ROOT) if manifest_path.is_relative_to(ROOT) else manifest_path
    before, rest = original.split(begin_marker, 1)
    _, after = rest.split(end_marker, 1)
    before_end_marker = "\n" if after.strip() else ""
    generated = f"{begin_marker}\n// Generated from {relative_manifest}. Do not edit by hand.\n\n{render_utilities(utilities)}{before_end_marker}{end_marker}"
    return before + generated + after


def replace_marker_block(path: Path, manifest_path: Path, utilities: list[Utility], begin_marker: str, end_marker: str, label: str) -> None:
    path.write_text(render_marker_block(path.read_text(encoding="utf-8"), path, manifest_path, utilities, begin_marker, end_marker, label), encoding="utf-8")


def check_or_write(path: Path, expected: str, check: bool, stale: list[Path]) -> None:
    if check:
        if not path.exists() or path.read_text(encoding="utf-8") != expected:
            stale.append(path)
    else:
        path.write_text(expected, encoding="utf-8")


def run(check: bool = False) -> list[Path]:
    token_sets = load_token_sets()
    stale: list[Path] = []
    spacing = load_json(SPACING_MANIFEST)
    spacing_utils = generate_spacing_utilities(spacing, token_sets); check_duplicates(spacing_utils)
    check_or_write(ROOT / spacing["output"], render_module(SPACING_MANIFEST, spacing_utils), check, stale)

    colors = load_json(COLORS_MANIFEST); text_color_utilities=[]; border_color_utilities=[]
    for target in colors["targets"]:
        utilities = generate_color_utilities(colors, target["prefix"]); check_duplicates(utilities)
        if target["prefix"] == "text": text_color_utilities = utilities
        if target["prefix"] == "border": border_color_utilities = utilities
        path = ROOT / target["output"]
        expected = render_marker_block(path.read_text(encoding="utf-8"), path, COLORS_MANIFEST, utilities, COLOR_BEGIN_MARKER, COLOR_END_MARKER, "color")
        check_or_write(path, expected, check, stale)

    typography = load_json(TYPOGRAPHY_MANIFEST)
    utilities = generate_grouped_utilities(typography, token_sets); check_duplicates(utilities); check_duplicates(utilities + text_color_utilities)
    path = ROOT / typography["output"]
    expected = render_marker_block(path.read_text(encoding="utf-8"), path, TYPOGRAPHY_MANIFEST, utilities, TYPOGRAPHY_BEGIN_MARKER, TYPOGRAPHY_END_MARKER, "typography")
    check_or_write(path, expected, check, stale)

    for manifest_path, manifest in [(LAYOUT_MANIFEST, load_json(LAYOUT_MANIFEST))]:
        utilities = generate_grouped_utilities(manifest, token_sets); check_duplicates(utilities)
        check_or_write(ROOT / manifest["output"], render_module(manifest_path, utilities), check, stale)

    for manifest_path in [FLEX_GRID_MANIFEST, DISPLAY_POSITION_INTERACTIVITY_ACCESSIBILITY_MANIFEST, MOTION_MANIFEST]:
        manifest = load_json(manifest_path)
        for target in manifest["targets"]:
            utilities = generate_grouped_utilities(target, token_sets); check_duplicates(utilities)
            check_or_write(ROOT / target["output"], render_module(manifest_path, utilities), check, stale)

    effects = load_json(EFFECTS_BORDERS_MANIFEST)
    for target in effects["targets"]:
        utilities = generate_grouped_utilities(target, token_sets); check_duplicates(utilities)
        path = ROOT / target["output"]
        if target["name"] == "effect":
            check_or_write(path, render_module(EFFECTS_BORDERS_MANIFEST, utilities), check, stale)
        elif target["name"] == "border_non_color":
            check_duplicates(utilities + border_color_utilities)
            expected = render_marker_block(path.read_text(encoding="utf-8"), path, EFFECTS_BORDERS_MANIFEST, utilities, BORDER_NON_COLOR_BEGIN_MARKER, BORDER_NON_COLOR_END_MARKER, "border")
            check_or_write(path, expected, check, stale)
        else:
            raise ValueError(f"unknown effects/borders target: {target['name']}")

    visual = load_json(VISUAL_DESIGN_MANIFEST)
    for target in visual["targets"]:
        utilities = generate_grouped_utilities(target, token_sets)
        for prefix in target.get("color_prefixes", []):
            utilities.extend(generate_color_utilities(colors, prefix))
        check_duplicates(utilities)
        path = ROOT / target["output"]
        if target["name"] == "background_gradient":
            expected = render_marker_block(path.read_text(encoding="utf-8"), path, VISUAL_DESIGN_MANIFEST, utilities, BACKGROUND_GRADIENT_BEGIN_MARKER, BACKGROUND_GRADIENT_END_MARKER, "background gradient")
            check_or_write(path, expected, check, stale)
        elif target["name"] in ["ring", "content"]:
            check_or_write(path, render_module(VISUAL_DESIGN_MANIFEST, utilities), check, stale)
        else:
            raise ValueError(f"unknown visual design target: {target['name']}")
    return sorted(stale)


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--check", action="store_true", help="fail if generated files are stale without writing them")
    args = parser.parse_args(argv)
    try:
        stale = run(check=args.check)
        if stale:
            for path in stale:
                print(f"stale generated file: {path.relative_to(ROOT)}", file=sys.stderr)
            return 1
    except Exception as error:
        print(f"error: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
