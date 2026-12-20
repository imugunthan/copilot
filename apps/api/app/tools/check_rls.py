"""Check that every PostgreSQL table with a workspace ID enforces RLS."""

import asyncio
import os
import sys

from sqlalchemy import text
from sqlalchemy.ext.asyncio import create_async_engine

UNPROTECTED_TABLES = text("""
    SELECT format('%I.%I', namespace.nspname, relation.relname)
    FROM pg_class AS relation
    JOIN pg_namespace AS namespace ON namespace.oid = relation.relnamespace
    JOIN pg_attribute AS attribute ON attribute.attrelid = relation.oid
    WHERE relation.relkind IN ('r', 'p')
      AND left(namespace.nspname, 3) <> 'pg_'
      AND namespace.nspname <> 'information_schema'
      AND attribute.attname = 'workspace_id'
      AND NOT attribute.attisdropped
      AND (
          NOT relation.relrowsecurity
          OR NOT relation.relforcerowsecurity
          OR NOT EXISTS (SELECT FROM pg_policy WHERE polrelid = relation.oid)
      )
    ORDER BY namespace.nspname, relation.relname
""")


async def find_unprotected_tables(database_url: str) -> list[str]:
    engine = create_async_engine(database_url)
    try:
        async with engine.connect() as connection:
            result = await connection.execute(UNPROTECTED_TABLES)
            return list(result.scalars())
    finally:
        await engine.dispose()


def main() -> int:
    database_url = os.environ.get("DATABASE_URL")
    if not database_url:
        print("DATABASE_URL is required", file=sys.stderr)
        return 2

    offenders = asyncio.run(find_unprotected_tables(database_url))
    if offenders:
        print("Tenant tables missing enabled, forced RLS or a policy:", file=sys.stderr)
        for table in offenders:
            print(f"  {table}", file=sys.stderr)
        return 1

    print("All tenant tables have enabled, forced RLS and a policy.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
