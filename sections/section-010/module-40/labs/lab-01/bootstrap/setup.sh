#!/usr/bin/env bash
# Runs inside the lab VM from /opt/astrona-lab, as the astrona user.
# Builds the starting state of the lab.
set -euo pipefail
lab="ats-157-lab-010-04-01"
if [[ "$(cat /etc/astrona-lab 2>/dev/null)" != "$lab" ]]; then
  printf 'Refusing to run outside the lab VM %s\n' "$lab" >&2
  exit 1
fi
lab_directory="$(cd "$(dirname "$0")/.." && pwd)"
source "$lab_directory/bootstrap/helpers.sh"
workspace=/home/student/trace-157-010-04-01
# The lab DNS hierarchy on the dummy interface lab-dns, with the root
# server, ns1.nic.lab and ns1.starfleet.lab on three addresses that differ
# in every attempt (never 10.53.0.53, the lab resolver). beacon gets a new
# address in every attempt too, so the answers must be read from a trace.
picked=()
while [[ ${#picked[@]} -lt 3 ]]; do
  candidate=$((2 + RANDOM % 240))
  [[ $candidate -eq 53 || " ${picked[*]} " == *" $candidate "* ]] && continue
  picked+=("$candidate")
done
root_ip="10.53.0.${picked[0]}"
tld_ip="10.53.0.${picked[1]}"
auth_ip="10.53.0.${picked[2]}"
beacon_ipv4="192.168.157.$((100 + RANDOM % 150))"
install_coredns
dns_addresses "$root_ip/24" "$tld_ip/24" "$auth_ip/24" 10.53.0.53/24
write_hierarchy "$root_ip" "$tld_ip" "$auth_ip"
root_file /etc/coredns/starfleet.lab.zone <<ZONE
\$ORIGIN starfleet.lab.
\$TTL 300
@        IN SOA   ns1 hostmaster 2026120101 7200 3600 1209600 300
@        IN NS    ns1
ns1      IN A     $auth_ip
bridge   IN A     192.168.157.10
relay    IN A     192.168.157.30
beacon   IN A     $beacon_ipv4
ZONE
start_coredns "$root_ip"
lab_resolver
new_workspace "$workspace"
# Fail the start when the trace does not reach the answer.
for attempt in $(seq 1 15); do
  dig +trace +time=2 @10.53.0.53 beacon.starfleet.lab | grep -q "$beacon_ipv4" && break
  sleep 1
done
dig +trace +time=2 @10.53.0.53 beacon.starfleet.lab | grep -q "$beacon_ipv4"
