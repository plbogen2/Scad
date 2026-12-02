"""Clean up SVG contours for 3D-printed cookie stamps.

1. Reports and removes tiny non-important contours (area < --min-area mm^2),
   such as eye glints, stray specks, and unprintable pinholes.
2. Optionally applies Ramer-Douglas-Peucker polyline simplification (--rdp).
"""

from __future__ import annotations

import argparse
import math
import re
import xml.etree.ElementTree as ET
from pathlib import Path


def _poly_area(pts: list[tuple[float, float]]) -> float:
    area = 0.0
    for i, (x1, y1) in enumerate(pts):
        x2, y2 = pts[(i + 1) % len(pts)]
        area += x1 * y2 - x2 * y1
    return 0.5 * area


def _rdp(pts: list[tuple[float, float]], eps: float) -> list[tuple[float, float]]:
    if len(pts) < 4 or eps <= 0:
        return pts
    x1, y1 = pts[0]
    x2, y2 = pts[-1]
    dx, dy = x2 - x1, y2 - y1
    denom = math.hypot(dx, dy)
    max_d, idx = -1.0, 0
    for i in range(1, len(pts) - 1):
        px, py = pts[i]
        d = math.hypot(px - x1, py - y1) if denom == 0 else abs(dy * px - dx * py + x2 * y1 - y2 * x1) / denom
        if d > max_d:
            max_d, idx = d, i
    if max_d > eps:
        left = _rdp(pts[: idx + 1], eps)
        right = _rdp(pts[idx:], eps)
        return left[:-1] + right
    return [pts[0], pts[-1]]


def clean_svg(
    input_path: Path,
    output_path: Path,
    min_area: float = 1.0,
    rdp_eps: float = 0.04,
) -> tuple[int, int]:
    """Strip contours smaller than min_area mm^2 and simplify polylines."""
    ET.register_namespace("", "http://www.w3.org/2000/svg")
    ns = "http://www.w3.org/2000/svg"
    tree = ET.parse(input_path)

    kept_total = 0
    removed_total = 0
    for p in tree.getroot().findall(f".//{{{ns}}}path"):
        subpaths = re.findall(r"M[^MzZ]*[zZ]?", p.attrib.get("d", ""))
        kept: list[str] = []
        for sp in subpaths:
            coords = re.findall(r"(-?\d+(?:\.\d+)?),(-?\d+(?:\.\d+)?)", sp)
            pts = [(float(x), float(y)) for x, y in coords]
            if len(pts) < 3:
                continue
            if abs(_poly_area(pts)) < min_area:
                removed_total += 1
                continue
            if len(pts) > 6 and rdp_eps > 0:
                pts = _rdp(pts, rdp_eps)
            kept.append("M " + " L ".join(f"{x:.3f},{y:.3f}" for x, y in pts) + " z")
            kept_total += 1
        p.attrib["d"] = " ".join(kept)

    tree.write(output_path, encoding="utf-8", xml_declaration=True)
    return kept_total, removed_total


def main() -> None:
    parser = argparse.ArgumentParser(description="Clean tiny contours and simplify SVG for cookie stamps.")
    parser.add_argument("input_svg", type=Path)
    parser.add_argument("output_svg", type=Path)
    parser.add_argument("--min-area", type=float, default=1.0, help="Drop contours smaller than this (mm^2).")
    parser.add_argument("--rdp", type=float, default=0.04, help="RDP simplification tolerance in mm.")
    args = parser.parse_args()
    kept, removed = clean_svg(args.input_svg, args.output_svg, args.min_area, args.rdp)
    print(f"Cleaned {args.input_svg.name}: kept={kept}, removed={removed} (< {args.min_area} mm^2)")


if __name__ == "__main__":
    main()
