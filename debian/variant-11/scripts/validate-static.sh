#!/bin/sh
set -eu
base=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
errors=0
for role in VPN-HQ VPN-BR HQ-SRV Remote-Client-V11; do
 [ -d "$base/$role" ] || { echo "MISSING role directory: $role"; errors=$((errors+1)); }
 [ -f "$base/$role/packages.txt" ] || { echo "MISSING packages.txt: $role"; errors=$((errors+1)); }
done
for f in "$base"/scripts/*.sh; do sh -n "$f" || { echo "SHELL SYNTAX ERROR: $f"; errors=$((errors+1)); }; done
if grep -RInE '<FILL_[A-Z0-9_]+>|FILL_AFTER_|FILL_FROM_|FILL_APPROVED_|FILL_IF_' "$base" --exclude='validate-static.sh'; then echo 'Unresolved template markers found (expected until live data is confirmed).'; fi
[ "$errors" -eq 0 ] || exit 1
echo 'Static structure and shell syntax checks passed; no live service/network tests were run.'
