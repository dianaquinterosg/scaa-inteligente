"""Conexiones SQLite compartidas por la API y las migraciones versionadas."""

from contextlib import contextmanager
from os import getuid
from pathlib import Path
import sqlite3
from typing import Iterator


class Database:
    def __init__(self, path: Path):
        self.path = path

    @contextmanager
    def connection(self) -> Iterator[sqlite3.Connection]:
        connection = sqlite3.connect(self.path, timeout=5)
        try:
            connection.execute("PRAGMA foreign_keys = ON")
            yield connection
            connection.commit()
        except Exception:
            connection.rollback()
            raise
        finally:
            connection.close()

    def initialize(self) -> None:
        self.path.parent.mkdir(mode=0o700, parents=True, exist_ok=True)
        try:
            self.path.touch(mode=0o600, exist_ok=False)
        except FileExistsError:
            pass

    def require_private(self) -> None:
        for path in (self.path.parent, self.path):
            permissions = path.lstat()
            if path.is_symlink() or permissions.st_uid != getuid() or permissions.st_mode & 0o077:
                raise PermissionError(f"Protege el directorio del entorno y SQLite con modos 0700 y 0600: {path}")

    def check(self) -> None:
        with self.connection() as connection:
            if connection.execute("PRAGMA quick_check").fetchone() != ("ok",):
                raise sqlite3.DatabaseError("Falló la comprobación SQLite")
