#!/usr/bin/env bash
# Runs inside the lab VM from /opt/astrona-lab, as the astrona user.
# Builds the starting state of the lab.
set -euo pipefail
lab="ats-157-lab-010-03-01"
if [[ "$(cat /etc/astrona-lab 2>/dev/null)" != "$lab" ]]; then
  printf 'Refusing to run outside the lab VM %s\n' "$lab" >&2
  exit 1
fi
lab_directory="$(cd "$(dirname "$0")/.." && pwd)"
source "$lab_directory/bootstrap/helpers.sh"
workspace=/home/student/resolver-157-010-03-01
# The lab DNS hierarchy on the dummy interface lab-dns: the root server on
# 10.53.0.1, ns1.nic.lab on 10.53.0.2, ns1.starfleet.lab on 10.53.0.3 and
# the lab resolver 10.53.0.53. scout and relay get new addresses in every
# attempt; console is not in DNS at all.
install_coredns
dns_addresses 10.53.0.1/24 10.53.0.2/24 10.53.0.3/24 10.53.0.53/24
write_hierarchy 10.53.0.1 10.53.0.2 10.53.0.3
scout_ipv4="192.168.157.$((100 + RANDOM % 70))"
relay_ipv4="192.168.157.$((170 + RANDOM % 80))"
root_file /etc/coredns/starfleet.lab.zone <<ZONE
\$ORIGIN starfleet.lab.
\$TTL 300
@        IN SOA   ns1 hostmaster 2026120101 7200 3600 1209600 300
@        IN NS    ns1
ns1      IN A     10.53.0.3
bridge   IN A     192.168.157.10
scout    IN A     $scout_ipv4
relay    IN A     $relay_ipv4
ZONE
start_coredns
# The two faults: the resolver asks the root server, which does no
# recursive lookups, and /etc/hosts has an old address for relay.
printf '[Resolve]\nDNS=10.53.0.1\nDomains=~lab\n' |
  root_file /etc/systemd/resolved.conf.d/lab-dns.conf
sudo systemctl restart systemd-resolved
sudo sed -i -e '/starfleet\.lab/d' -e '/[[:space:]]console$/d' /etc/hosts
printf '192.168.157.99  relay.starfleet.lab\n' | sudo tee -a /etc/hosts >/dev/null
new_workspace "$workspace"
# Fail the start when the faults are not in place.
[[ "$(dig +short @10.53.0.53 scout.starfleet.lab)" == "$scout_ipv4" ]]
! getent hosts scout.starfleet.lab >/dev/null
grep -q '^192\.168\.157\.99[[:space:]]*relay\.starfleet\.lab' /etc/hosts
grep -q '^127\.0\.0\.1[[:space:]]*localhost' /etc/hosts
