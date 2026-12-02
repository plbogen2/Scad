"""Generate Printables-ready upload bundles for stamp_cookie_cutters."""

from __future__ import annotations

import argparse
import json
import re
import shutil
from dataclasses import dataclass
from pathlib import Path


@dataclass(frozen=True)
class CutterInfo:
    """Metadata extracted from a cutter folder and its SCAD source."""

    slug: str
    title: str
    is_two_piece: bool
    cutter_height: str | None
    stamp_height: str | None
    base_height: str | None


def _extract_param(scad_text: str, name: str) -> str | None:
    match = re.search(rf"\b{re.escape(name)}\s*=\s*([0-9]+(?:\.[0-9]+)?)\s*;", scad_text)
    return match.group(1) if match else None


def inspect_cutter(cutter_dir: Path) -> CutterInfo:
    """Inspect a cutter directory and extract Printables metadata."""
    scad_files = sorted(cutter_dir.glob("*.scad"))
    if not scad_files:
        raise FileNotFoundError(f"No .scad file found in {cutter_dir}")

    scad_text = scad_files[0].read_text(encoding="utf-8", errors="replace")
    slug = cutter_dir.name
    title = f"{slug.replace('-', ' ').replace('_', ' ').title()} Cookie Cutter"
    is_two_piece = "cookie(" in scad_text or "stamp(" in scad_text
    if is_two_piece:
        title += " & Stamp"

    return CutterInfo(
        slug=slug,
        title=title,
        is_two_piece=is_two_piece,
        cutter_height=_extract_param(scad_text, "cutter_height"),
        stamp_height=_extract_param(scad_text, "stamp_height"),
        base_height=_extract_param(scad_text, "base_height"),
    )


def build_description(info: CutterInfo) -> str:
    """Render a concise Printables description markdown string."""
    kind = "two-piece cookie cutter and matching emboss stamp" if info.is_two_piece else "cookie cutter"
    lines = [
        f"Parametric {kind} ({info.title}).",
        "",
        "### Print Settings",
        "- **Material:** Food-safe PLA or PETG",
        "- **Layer height:** 0.15-0.20 mm",
        "- **Perimeters:** 3 walls minimum",
        "- **Infill:** 15-20%",
        "- **Supports:** None needed",
        "",
        "### How to Use",
        "1. Roll dough to 6-8 mm thickness.",
        "2. Press the cutter straight down and lift cleanly.",
    ]
    if info.is_two_piece:
        lines.append("3. Press the stamp into the cut dough to emboss the design before baking.")
    if info.cutter_height:
        lines.extend(["", f"- Cutter wall height: {info.cutter_height} mm"])
    return "\n".join(lines) + "\n"


def prepare_bundle(repo_root: Path, cutter_slug: str, out_root: Path | None = None) -> Path:
    """Create a Printables-ready bundle directory for one cutter."""
    cutter_dir = repo_root / "cutters" / cutter_slug
    if not cutter_dir.is_dir():
        raise FileNotFoundError(f"Cutter directory not found: {cutter_dir}")

    info = inspect_cutter(cutter_dir)
    dest_dir = (out_root or (repo_root / "printables")) / cutter_slug
    dest_dir.mkdir(parents=True, exist_ok=True)

    stl_src = repo_root / "STLs" / f"{cutter_slug}.stl"
    png_src = repo_root / "PNGs" / f"{cutter_slug}.png"
    stl_name = stl_src.name if stl_src.is_file() else None
    png_name = png_src.name if png_src.is_file() else None

    if stl_name:
        shutil.copy2(stl_src, dest_dir / stl_name)
    if png_name:
        shutil.copy2(png_src, dest_dir / png_name)

    description = build_description(info)
    (dest_dir / "description.md").write_text(description, encoding="utf-8")

    tags = ["cookie cutter", "baking", "kitchen", cutter_slug.replace("-", " ")]
    if info.is_two_piece:
        tags.append("cookie stamp")

    metadata = {
        "slug": info.slug,
        "title": info.title,
        "summary": f"3D-printable {info.title.lower()}.",
        "category": "Household > Kitchen",
        "tags": tags,
        "license": "CC BY 4.0",
        "stlFile": stl_name,
        "imageFile": png_name,
        "descriptionFile": "description.md",
    }
    (dest_dir / "metadata.json").write_text(json.dumps(metadata, indent=2) + "\n", encoding="utf-8")
    return dest_dir


def main() -> None:
    parser = argparse.ArgumentParser(description="Prepare Printables upload bundles.")
    parser.add_argument("--repo", type=Path, default=Path(__file__).resolve().parents[1])
    parser.add_argument("--cutter", help="Specific cutter slug (default: all).")
    args = parser.parse_args()

    if args.cutter:
        out = prepare_bundle(args.repo, args.cutter)
        print(f"Prepared bundle: {out}")
        return

    for d in sorted((args.repo / "cutters").iterdir()):
        if d.is_dir() and list(d.glob("*.scad")):
            out = prepare_bundle(args.repo, d.name)
            print(f"Prepared bundle: {out}")


if __name__ == "__main__":
    main()
