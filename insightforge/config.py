import os
from dataclasses import dataclass
from pathlib import Path

from dotenv import load_dotenv


def load_environment(env_file: str | Path = ".env") -> bool:
    return load_dotenv(dotenv_path=Path(env_file), override=False)


@dataclass(frozen=True)
class PostgresSettings:
    host: str
    port: int
    database: str
    user: str
    password: str

    @classmethod
    def from_environment(cls) -> "PostgresSettings":
        required = ("POSTGRES_DB", "POSTGRES_USER", "POSTGRES_PASSWORD")
        missing = [name for name in required if not os.environ.get(name)]
        if missing:
            raise ValueError(
                f"Missing required database settings: {', '.join(missing)}"
            )

        port_value = os.environ.get("POSTGRES_PORT", "5432")
        try:
            port = int(port_value)
        except ValueError as error:
            raise ValueError("POSTGRES_PORT must be an integer") from error
        if not 1 <= port <= 65535:
            raise ValueError("POSTGRES_PORT must be between 1 and 65535")

        return cls(
            host=os.environ.get("POSTGRES_HOST", "localhost"),
            port=port,
            database=os.environ["POSTGRES_DB"],
            user=os.environ["POSTGRES_USER"],
            password=os.environ["POSTGRES_PASSWORD"],
        )
