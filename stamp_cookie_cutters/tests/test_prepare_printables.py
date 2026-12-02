"""Unit tests for scripts/prepare_printables.py."""

from __future__ import annotations

import json
import sys
from pathlib import Path

import pytest

SCRIPTS_DIR = Path(__file__).resolve().parents[1] / "scripts"
if str(SCRIPTS_DIR) not in sys.path:
    sys.path.insert(0, str(SCRIPTS_DIR))

from prepare_printables import inspect_cutter, main, prepare_bundle


def _make_repo(tmp_path: Path, *, two_piece: bool = True, with_assets: bool = True) -> Path:
    repo = tmp_path / "repo"
    cutter_dir = repo / "cutters" / "test-shape"
    cutter_dir.mkdir(parents=True)
    call = 'cookie("a.svg", "b.svg", params);' if two_piece else 'cutter("a.svg", params);'
    (cutter_dir / "test_shape.scad").write_text(
        f"base_height = 4;\nstamp_height = 6;\ncutter_height = 25;\n{call}\n",
        encoding="utf-8",
    )
    if with_assets:
        (repo / "STLs").mkdir()
        (repo / "PNGs").mkdir()
        (repo / "STLs" / "test-shape.stl").write_bytes(b"solid test\nendsolid test\n")
        (repo / "PNGs" / "test-shape.png").write_bytes(b"PNGDATA")
    return repo


def test_prepare_two_piece_bundle(tmp_path: Path) -> None:
    repo = _make_repo(tmp_path, two_piece=True, with_assets=True)
    out = prepare_bundle(repo, "test-shape")
    meta = json.loads((out / "metadata.json").read_text(encoding="utf-8"))
    assert meta["title"] == "Test Shape Cookie Cutter & Stamp"
    assert "cookie stamp" in meta["tags"]
    assert (out / "test-shape.stl").is_file()
    assert (out / "test-shape.png").is_file()
    desc = (out / "description.md").read_text(encoding="utf-8")
    assert "Cutter wall height: 25 mm" in desc


def test_prepare_cutter_only_without_assets(tmp_path: Path) -> None:
    repo = _make_repo(tmp_path, two_piece=False, with_assets=False)
    out = prepare_bundle(repo, "test-shape", out_root=tmp_path / "custom_out")
    meta = json.loads((out / "metadata.json").read_text(encoding="utf-8"))
    assert meta["title"] == "Test Shape Cookie Cutter"
    assert meta["stlFile"] is None
    assert meta["imageFile"] is None


def test_missing_cutter_and_missing_scad(tmp_path: Path) -> None:
    repo = tmp_path / "repo"
    (repo / "cutters" / "empty-dir").mkdir(parents=True)
    with pytest.raises(FileNotFoundError):
        prepare_bundle(repo, "nonexistent")
    with pytest.raises(FileNotFoundError):
        inspect_cutter(repo / "cutters" / "empty-dir")


def test_cli_single_and_all(tmp_path: Path, monkeypatch: pytest.MonkeyPatch) -> None:
    repo = _make_repo(tmp_path, two_piece=True, with_assets=True)
    monkeypatch.setattr(sys, "argv", ["prepare_printables.py", "--repo", str(repo), "--cutter", "test-shape"])
    main()
    assert (repo / "printables" / "test-shape" / "metadata.json").is_file()

    monkeypatch.setattr(sys, "argv", ["prepare_printables.py", "--repo", str(repo)])
    main()
    assert (repo / "printables" / "test-shape" / "description.md").is_file()
