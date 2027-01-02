"""TEMPLATE pytest tests for template.py. Copy next to your script's tests/ folder and rename with it.

Run from this folder:  python -m pytest test_template.py
Fake data only, written to pytest's tmp_path.
"""

from __future__ import annotations

import sys
from collections.abc import Callable
from pathlib import Path

import pandas as pd
import pytest

sys.path.insert(0, str(Path(__file__).resolve().parent))
import template  # noqa: E402


@pytest.fixture
def extract(tmp_path: Path) -> Path:
    """A fake extract with one blank status and an all-digit code with leading zeros."""
    path = tmp_path / "extract.csv"
    pd.DataFrame(
        {
            "policy_id": ["POL-000001", "POL-000002", "POL-000003", "POL-000004"],
            "branch_code": ["0001", "0002", "0003", "0004"],
            "status": ["Active", "Lapsed", "Active", ""],
        }
    ).to_csv(path, index=False)
    return path


@pytest.fixture
def old_output(tmp_path: Path) -> Path:
    """A finished summary from an earlier run."""
    path = tmp_path / "summary.csv"
    path.write_text("finished earlier", encoding="utf-8")
    return path


def save_half_then(problem: BaseException) -> Callable[..., None]:
    """Stand in for DataFrame.to_csv: write half the file, then hit the problem."""

    def half_save(_frame: pd.DataFrame, path: Path, **_options: object) -> None:
        Path(path).write_text("status,cou", encoding="utf-8")
        raise problem

    return half_save


class TestNormalInput:
    def test_counts_by_column(self, extract: Path) -> None:
        summary = template.summarize(template.load_extract(extract, ["status"]), "status")
        assert dict(zip(summary["status"], summary["count"], strict=True)) == {"(blank)": 1, "Active": 2, "Lapsed": 1}

    def test_keeps_leading_zeros(self, extract: Path) -> None:
        # Every value is digits. One value with a letter would make pandas read the column as text anyway.
        frame = template.load_extract(extract, ["branch_code"])
        assert frame["branch_code"].tolist() == ["0001", "0002", "0003", "0004"]


class TestBadInput:
    def test_missing_column(self, extract: Path) -> None:
        with pytest.raises(ValueError, match="Missing columns: region"):
            template.load_extract(extract, ["region"])

    def test_unsupported_type(self, tmp_path: Path) -> None:
        with pytest.raises(ValueError, match="Unsupported"):
            template.load_extract(tmp_path / "data.json", ["status"])


class TestMain:
    def test_dry_run_writes_nothing(self, extract: Path, tmp_path: Path) -> None:
        output = tmp_path / "summary.csv"
        template.main(["--input", str(extract), "--group-by", "status", "--output", str(output)])
        assert not output.exists()

    def test_write_saves_output(self, extract: Path, tmp_path: Path) -> None:
        output = tmp_path / "summary.csv"
        template.main(["--input", str(extract), "--group-by", "status", "--output", str(output), "--write"])
        saved = pd.read_csv(output, dtype=str)
        assert dict(zip(saved["status"], saved["count"], strict=True)) == {"(blank)": "1", "Active": "2", "Lapsed": "1"}

    def test_refuses_to_overwrite_input(self, extract: Path) -> None:
        code = template.main(["--input", str(extract), "--group-by", "status", "--output", str(extract), "--write"])
        assert code == 2

    def test_blank_values_exit_1(self, extract: Path) -> None:
        assert template.main(["--input", str(extract), "--group-by", "status"]) == 1

    def test_missing_file_exit_2(self, tmp_path: Path) -> None:
        assert template.main(["--input", str(tmp_path / "none.csv"), "--group-by", "status"]) == 2


class TestInterruptedSave:
    def test_full_disk_keeps_old_output(self, extract: Path, old_output: Path, monkeypatch: pytest.MonkeyPatch) -> None:
        monkeypatch.setattr(pd.DataFrame, "to_csv", save_half_then(OSError("No space left on device")))
        code = template.main(["--input", str(extract), "--group-by", "status", "--output", str(old_output), "--write"])
        assert code == 2
        assert old_output.read_text(encoding="utf-8") == "finished earlier"
        assert not list(old_output.parent.glob("*.partial"))

    def test_stopped_halfway_then_rerun(self, extract: Path, old_output: Path, monkeypatch: pytest.MonkeyPatch) -> None:
        arguments = ["--input", str(extract), "--group-by", "status", "--output", str(old_output), "--write"]
        with monkeypatch.context() as patch:
            patch.setattr(pd.DataFrame, "to_csv", save_half_then(KeyboardInterrupt()))
            with pytest.raises(KeyboardInterrupt):
                template.main(arguments)
        assert old_output.read_text(encoding="utf-8") == "finished earlier"

        template.main(arguments)
        assert len(pd.read_csv(old_output)) == 3
        assert not list(old_output.parent.glob("*.partial"))
