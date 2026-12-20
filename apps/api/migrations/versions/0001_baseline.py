"""Install database primitives for later schema revisions."""

from alembic import op

revision = "0001_baseline"
down_revision = None
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.execute("CREATE EXTENSION vector")
    op.execute("CREATE EXTENSION citext")

    # PostgreSQL 16 provides random UUIDs but lacks a built-in UUIDv7 function.
    # Replace the first 48 bits with Unix milliseconds and set the version nibble.
    op.execute(
        """
        CREATE FUNCTION public.uuidv7() RETURNS uuid
        LANGUAGE plpgsql VOLATILE SET search_path = pg_catalog AS $$
        DECLARE
            milliseconds bigint := floor(extract(epoch FROM clock_timestamp()) * 1000)::bigint;
            bytes bytea := uuid_send(gen_random_uuid());
        BEGIN
            bytes := overlay(bytes placing substring(int8send(milliseconds) from 3) from 1 for 6);
            RETURN encode(set_byte(bytes, 6, (get_byte(bytes, 6) & 15) | 112), 'hex')::uuid;
        END;
        $$
        """
    )
    op.execute(
        """
        CREATE FUNCTION public.touch_updated_at() RETURNS trigger
        LANGUAGE plpgsql SET search_path = pg_catalog AS $$
        BEGIN
            NEW.updated_at := now();
            RETURN NEW;
        END;
        $$
        """
    )
    op.execute(
        """
        CREATE FUNCTION public.forbid_update() RETURNS trigger
        LANGUAGE plpgsql SET search_path = pg_catalog AS $$
        BEGIN
            RAISE EXCEPTION '% rows are append-only', TG_TABLE_NAME;
        END;
        $$
        """
    )
    op.execute(
        """
        DO $$
        BEGIN
            IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'copilot_app') THEN
                CREATE ROLE copilot_app LOGIN NOINHERIT NOBYPASSRLS;
            END IF;

            IF EXISTS (
                SELECT FROM pg_roles
                WHERE rolname = 'copilot_app'
                AND (rolsuper OR rolcreatedb OR rolcreaterole OR rolreplication OR rolbypassrls)
            ) OR has_schema_privilege('copilot_app', 'public', 'CREATE') THEN
                RAISE EXCEPTION 'copilot_app must be unprivileged and cannot create tables in public';
            END IF;
        END;
        $$
        """
    )


def downgrade() -> None:
    # The cluster-wide app role may also serve other databases.
    op.execute("DROP FUNCTION public.forbid_update()")
    op.execute("DROP FUNCTION public.touch_updated_at()")
    op.execute("DROP FUNCTION public.uuidv7()")
    op.execute("DROP EXTENSION citext")
    op.execute("DROP EXTENSION vector")
