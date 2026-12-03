import os
import shutil
import subprocess
import sys
from collections.abc import Sequence
from pathlib import Path

from insightforge.config import PostgresSettings, load_environment


def main(arguments: Sequence[str] | None = None) -> int:
    project_root = Path(__file__).resolve().parents[1]
    project_directory = project_root / "dbt_project"
    load_environment(project_root / ".env")

    settings = PostgresSettings.from_environment()
    os.environ["DBT_ENV_SECRET_POSTGRES_PASSWORD"] = settings.password

    executable = shutil.which("dbt")
    if executable is None:
        executable_path = Path(sys.executable).with_name(
            "dbt.exe" if os.name == "nt" else "dbt"
        )
        if not executable_path.is_file():
            raise FileNotFoundError("dbt is not installed in the active environment")
        executable = str(executable_path)

    command = [
        executable,
        *(arguments if arguments is not None else sys.argv[1:]),
        "--project-dir",
        ".",
        "--profiles-dir",
        ".",
    ]
    return subprocess.run(command, cwd=project_directory, check=False).returncode


if __name__ == "__main__":
    raise SystemExit(main())
