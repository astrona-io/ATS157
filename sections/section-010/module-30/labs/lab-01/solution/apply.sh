#!/usr/bin/env bash
# The reference solution. Runs inside the lab VM from /opt/astrona-lab, as
# the astrona user; every command the learner types runs as student.
set -euo pipefail
lab="ats-157-lab-010-03-01"
if [[ "$(cat /etc/astrona-lab 2>/dev/null)" != "$lab" ]]; then
  printf 'Refusing to run outside the lab VM %s\n' "$lab" >&2
  exit 1
fi
lab_directory="$(cd "$(dirname "$0")/.." && pwd)"
source "$lab_directory/bootstrap/helpers.sh"
workspace=/home/student/resolver-157-010-03-01
# Task 1: add console to /etc/hosts.
printf '192.168.157.40  console.starfleet.lab  console\n' | sudo tee -a /etc/hosts >/dev/null
# Task 2: point the resolver at the lab resolver and restart it.
printf '[Resolve]\nDNS=10.53.0.53\nDomains=~lab\n' |
  sudo tee /etc/systemd/resolved.conf.d/lab-dns.conf >/dev/null
sudo systemctl restart systemd-resolved
# Task 3: remove the old relay line.
sudo sed -i '/relay\.starfleet\.lab/d' /etc/hosts
