from pathlib import Path

from dotenv import load_dotenv


def load_environment(env_file: str | Path = ".env") -> bool:
    return load_dotenv(dotenv_path=Path(env_file), override=False)
