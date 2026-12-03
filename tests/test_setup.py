import os
from pathlib import Path

import pytest

from insightforge.config import load_environment


def test_environment_loader_reads_env_file(
    tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    variable = "INSIGHTFORGE_SMOKE_TEST"
    monkeypatch.delenv(variable, raising=False)
    env_file = tmp_path / ".env"
    env_file.write_text(f"{variable}=loaded\n", encoding="utf-8")

    assert load_environment(env_file)
    assert os.environ[variable] == "loaded"
