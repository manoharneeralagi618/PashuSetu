"""Apply SQL files in db/migrations in name order. Each file runs once, inside a transaction.

Usage:
    python db/migrate.py            apply pending migrations
    python db/migrate.py --status   list applied and pending files
"""

import os
import sys
from pathlib import Path

import psycopg
from dotenv import load_dotenv

ROOT = Path(__file__).resolve().parent
MIGRATIONS = ROOT / "migrations"
load_dotenv(ROOT.parent / "backend" / ".env")


def main() -> int:
    url = os.environ.get("DATABASE_URL")
    if not url:
        print("DATABASE_URL is not set in backend/.env")
        return 1

    files = sorted(MIGRATIONS.glob("*.sql"))
    with psycopg.connect(url) as conn:
        conn.execute(
            "create table if not exists public.schema_migrations ("
            " filename text primary key, applied_at timestamptz not null default now())"
        )
        conn.execute("alter table public.schema_migrations enable row level security")
        conn.commit()
        applied = {r[0] for r in conn.execute("select filename from public.schema_migrations")}

        if "--status" in sys.argv:
            for f in files:
                print(("applied  " if f.name in applied else "pending  ") + f.name)
            return 0

        pending = [f for f in files if f.name not in applied]
        if not pending:
            print("Nothing to apply.")
            return 0

        for f in pending:
            print(f"Applying {f.name} ...", end=" ")
            try:
                with conn.transaction():
                    conn.execute(f.read_text(encoding="utf-8"))
                    conn.execute("insert into public.schema_migrations (filename) values (%s)", (f.name,))
            except Exception as exc:
                print("failed")
                print(exc)
                return 1
            print("done")
    return 0


if __name__ == "__main__":
    sys.exit(main())
