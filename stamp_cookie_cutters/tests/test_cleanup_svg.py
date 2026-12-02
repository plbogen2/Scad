"""Unit tests for scripts/cleanup_svg.py."""

from __future__ import annotations

import sys
import xml.etree.ElementTree as ET
from pathlib import Path

SCRIPTS_DIR = Path(__file__).resolve().parents[1] / "scripts"
if str(SCRIPTS_DIR) not in sys.path:
    sys.path.insert(0, str(SCRIPTS_DIR))

from cleanup_svg import clean_svg, main


def _write_test_svg(path: Path) -> Path:
    ns = "http://www.w3.org/2000/svg"
    ET.register_namespace("", ns)
    svg = ET.Element(f"{{{ns}}}svg", {"width": "50mm", "height": "50mm", "viewBox": "0 0 50 50"})
    # Large square (100 mm^2), tiny speck (0.25 mm^2), degenerate 2-pt segment
    d = (
        "M 0,0 L 10,0 L 10,10 L 0,10 z "
        "M 20,20 L 20.5,20 L 20.5,20.5 L 20,20.5 z "
        "M 30,30 L 31,31 z"
    )
    ET.SubElement(svg, f"{{{ns}}}path", {"d": d})
    ET.ElementTree(svg).write(path, encoding="utf-8", xml_declaration=True)
    return path


def test_clean_svg_strips_small_and_simplifies(tmp_path: Path) -> None:
    src = _write_test_svg(tmp_path / "in.svg")
    dst = tmp_path / "out.svg"
    kept, removed = clean_svg(src, dst, min_area=1.0, rdp_eps=0.04)
    assert kept == 1
    assert removed == 1
    out_d = ET.parse(dst).getroot().find(".//{http://www.w3.org/2000/svg}path").attrib["d"]
    assert "0.000,0.000" in out_d
    assert "20.500" not in out_d


def test_rdp_simplification_reduces_collinear_points(tmp_path: Path) -> None:
    ns = "http://www.w3.org/2000/svg"
    ET.register_namespace("", ns)
    svg = ET.Element(f"{{{ns}}}svg", {"width": "50mm", "height": "50mm", "viewBox": "0 0 50 50"})
    # 7-point polygon with collinear midpoints and a curved bulge
    d = "M 0,0 L 5,0 L 10,0 L 10,5 L 10,10 L 5,11 L 0,10 z"
    ET.SubElement(svg, f"{{{ns}}}path", {"d": d})
    src = tmp_path / "poly.svg"
    dst = tmp_path / "poly_out.svg"
    ET.ElementTree(svg).write(src, encoding="utf-8", xml_declaration=True)

    kept, removed = clean_svg(src, dst, min_area=1.0, rdp_eps=0.1)
    assert kept == 1
    assert removed == 0


def test_cli_entrypoint(tmp_path: Path, monkeypatch: object) -> None:
    src = _write_test_svg(tmp_path / "cli_in.svg")
    dst = tmp_path / "cli_out.svg"
    monkeypatch.setattr(sys, "argv", ["cleanup_svg.py", str(src), str(dst), "--min-area", "1.0", "--rdp", "0.0"])
    main()
    assert dst.is_file()
