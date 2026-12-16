"""Configura la credencial desde una terminal privada en el Mac anfitrión."""

import argparse
from getpass import getpass, GetPassWarning
import sys
import warnings

from .administration import Administration
from .database import Database
from .migrate import migrate
from .settings import Settings


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--replace", action="store_true", help="Reemplaza la credencial y revoca la sesión")
    args = parser.parse_args()
    if not sys.stdin.isatty():
        parser.exit(1, "Usa una terminal interactiva privada.\n")
    settings = Settings.from_env()
    print(f"Directorio del entorno: {settings.database_path.parent}")
    try:
        with warnings.catch_warnings():
            warnings.simplefilter("error", GetPassWarning)
            password = getpass("Contraseña administrativa: ")
            if password != getpass("Confirmar contraseña: "):
                raise ValueError("Las contraseñas no coinciden.")
        database = Database(settings.database_path)
        database.initialize()
        database.require_private()
        migrate(database)
        Administration(database).configure(password, replace=args.replace)
    except (GetPassWarning, OSError, ValueError) as error:
        parser.exit(1, f"{error}\n")
    print("Credencial configurada.")


if __name__ == "__main__":
    main()
