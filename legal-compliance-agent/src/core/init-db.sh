#!/usr/bin/env bash
# Initialize the Legal/Compliance Agent SQLite database
# Usage: ./src/core/init-db.sh

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)"
DB_PATH="$PROJECT_DIR/data/compliance_agent.db"
SCHEMA_PATH="$SCRIPT_DIR/schema.sql"

# Create data directory if it doesn't exist
mkdir -p "$PROJECT_DIR/data"

if [ -f "$DB_PATH" ]; then
  echo "Database already exists at $DB_PATH"
  echo "To reinitialize, delete the file and run this script again."
  exit 0
fi

echo "Initializing database at $DB_PATH..."
sqlite3 "$DB_PATH" < "$SCHEMA_PATH"
echo "Database initialized successfully."

# Verify tables
echo ""
echo "Tables created:"
sqlite3 "$DB_PATH" ".tables"
echo ""
echo "Views created:"
sqlite3 "$DB_PATH" "SELECT name FROM sqlite_master WHERE type='view';"
