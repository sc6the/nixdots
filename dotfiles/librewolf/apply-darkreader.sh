#!/usr/bin/env bash
# Write darkreader.json into Dark Reader's settings. Close LibreWolf first.
# Usage: apply-darkreader.sh [profile-dir]
set -euo pipefail
here=$(dirname "$(readlink -f "$0")")
profile=${1:-$(echo ~/.config/librewolf/librewolf/*.default)}
db=$profile/storage-sync-v2.sqlite
pid=$(readlink "$profile/lock" 2>/dev/null | sed 's/.*+//') || true
if [ -n "${pid:-}" ] && [ -d "/proc/$pid" ]; then echo "LibreWolf is running, close it first"; exit 1; fi
sql() { nix shell -f '<nixpkgs>' sqlite -c sqlite3 "$db" "$@"; }
cur=$(sql "select data from storage_sync_data where ext_id='addon@darkreader.org'")
[ -n "$cur" ] || { echo "No Dark Reader settings yet: open LibreWolf once, close it, run again"; exit 1; }
cp "$db" "$db.bak"
new=$(jq -c --slurpfile t "$here/darkreader.json" '. * $t[0]' <<<"$cur")
sql "update storage_sync_data set data='${new//\'/\'\'}', sync_change_counter=sync_change_counter+1 where ext_id='addon@darkreader.org'"
echo "Dark Reader settings applied (backup: $db.bak)"
