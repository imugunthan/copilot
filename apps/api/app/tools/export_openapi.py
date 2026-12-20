"""Export the FastAPI OpenAPI document to stdout."""

import sys

import yaml  # type: ignore[import-untyped]

from app.main import app


def main() -> None:
    yaml.safe_dump(app.openapi(), sys.stdout, sort_keys=False)


if __name__ == "__main__":
    main()
