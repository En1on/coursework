#!/bin/sh
set -eu
echo '=== Host ==='
hostnamectl --static 2>/dev/null || hostname
echo '=== OS / architecture ==='
. /etc/os-release 2>/dev/null || true
printf '%s %s\n' "${PRETTY_NAME:-unknown}" "$(dpkg --print-architecture 2>/dev/null || uname -m)"
echo '=== Interfaces ==='
ip -br link
ip -br addr
echo '=== Routes / rules ==='
ip route
ip rule
echo '=== Listeners ==='
ss -lntup 2>/dev/null || true
echo '=== Relevant services ==='
for s in strongswan-starter strongswan bind9 smbd nmbd ssh cups chrony snmpd rsyslog systemd-networkd NetworkManager; do systemctl is-active "$s" 2>/dev/null || true; done
echo '=== IPsec status ==='
if command -v swanctl >/dev/null 2>&1; then swanctl --list-sas 2>&1 || true; fi
if command -v ipsec >/dev/null 2>&1; then ipsec statusall 2>&1 || true; fi
echo '=== Network config file names ==='
find /etc/systemd/network /etc/network/interfaces.d /etc/NetworkManager/system-connections -maxdepth 2 -type f -printf '%p\n' 2>/dev/null || true
echo 'Read-only collection. Redact secrets before sharing.'
