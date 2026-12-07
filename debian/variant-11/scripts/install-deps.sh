#!/bin/sh
set -eu
[ "$(id -u)" -eq 0 ] || { echo "Run as root: sudo $0 <VPN-HQ|VPN-BR|HQ-SRV|Remote-Client-V11>" >&2; exit 1; }
role=${1:-}
base=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
case "$role" in VPN-HQ|VPN-BR|HQ-SRV|Remote-Client-V11) ;; *) echo "Unknown role: $role" >&2; exit 2 ;; esac
packages="$base/$role/packages.txt"
[ -f "$packages" ] || { echo "Missing $packages" >&2; exit 3; }
# Installs packages only; does not copy configs, alter networking or enable services.
apt-get update
xargs -r apt-get install -y < "$packages"
