"""Seed local sample projects."""

import os
import sys


def main() -> int:
    if os.environ.get("APP_ENV", "").strip().casefold() == "production":
        print("seeding is disabled in production", file=sys.stderr)
        return 1

    print("0 projects seeded (stub): nothing to do")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
