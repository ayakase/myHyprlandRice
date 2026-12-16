#!/usr/bin/env bash
# Safe rollback: stop the test session and point at installer backups.
set -u
REPO="$(cd "$(dirname "$0")/.." && pwd)"

bash "$REPO/scripts/teardown.sh" 2>/dev/null || true

BACKUP_ROOT="${XDG_STATE_HOME:-$HOME/.local/state}/static-rice-backups"
cat <<EOF

Test session stopped. The live session was not touched.

Installer backups are kept in:
  $BACKUP_ROOT

If you installed this rice over existing config and need to restore, extract the
latest archive from that directory into your home:
  tar -xzPf "$BACKUP_ROOT/<timestamp>.tar.gz"

EOF
