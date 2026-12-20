"""Apply the shared workspace policy to a table during an online migration."""

from alembic import op
from sqlalchemy import inspect


def enable_workspace_rls(table_name: str, *, schema: str = "public") -> None:
    connection = op.get_bind()
    columns = inspect(connection).get_columns(table_name, schema=schema)
    if "workspace_id" not in {column["name"] for column in columns}:
        raise ValueError(f"{schema}.{table_name} requires workspace_id for row-level security")

    quote = connection.dialect.identifier_preparer.quote
    table = f"{quote(schema)}.{quote(table_name)}"
    policy = quote(f"{table_name}_tenant")
    workspace = "workspace_id = current_setting('app.workspace_id')::uuid"

    op.execute(f"ALTER TABLE {table} ENABLE ROW LEVEL SECURITY")
    op.execute(f"ALTER TABLE {table} FORCE ROW LEVEL SECURITY")
    op.execute(f"CREATE POLICY {policy} ON {table} USING ({workspace}) WITH CHECK ({workspace})")
