#!/usr/bin/env bash
# Runs inside the lab VM from /opt/astrona-lab, as the astrona user.
# Builds the starting state of the lab.
set -euo pipefail
lab="ats-157-lab-010-02-01"
if [[ "$(cat /etc/astrona-lab 2>/dev/null)" != "$lab" ]]; then
  printf 'Refusing to run outside the lab VM %s\n' "$lab" >&2
  exit 1
fi
lab_directory="$(cd "$(dirname "$0")/.." && pwd)"
source "$lab_directory/bootstrap/helpers.sh"
workspace=/home/student/records-157-010-02-01
# The lab DNS hierarchy on the dummy interface lab-dns: the root server on
# 10.53.0.1, ns1.nic.lab on 10.53.0.2, ns1.starfleet.lab on 10.53.0.3 and
# the lab resolver 10.53.0.53. The records the task asks about differ in
# every attempt, so the answers must be read from the lab DNS server.
install_coredns
dns_addresses 10.53.0.1/24 10.53.0.2/24 10.53.0.3/24 10.53.0.53/24
write_hierarchy 10.53.0.1 10.53.0.2 10.53.0.3
probe_ipv4="192.168.157.$((100 + RANDOM % 150))"
probe_ipv6="2001:db8:157::$(printf '%x' $((0x100 + RANDOM % 0xe00)))"
aliases=(bridge scout relay)
alias_target="${aliases[RANDOM % 3]}"
mail_hosts=(comms dispatch harbor post)
mail_host="${mail_hosts[RANDOM % 4]}"
root_file /etc/coredns/starfleet.lab.zone <<ZONE
\$ORIGIN starfleet.lab.
\$TTL 300
@          IN SOA   ns1 hostmaster 2026120101 7200 3600 1209600 300
@          IN NS    ns1
@          IN MX    10 $mail_host
@          IN TXT   "v=spf1 mx -all"
ns1        IN A     10.53.0.3
bridge     IN A     192.168.157.10
scout      IN A     192.168.157.20
relay      IN A     192.168.157.30
$mail_host IN A     192.168.157.25
probe      IN A     $probe_ipv4
probe      IN AAAA  $probe_ipv6
console    IN CNAME $alias_target
ZONE
start_coredns
lab_resolver
new_workspace "$workspace"
# Fail the start when the lab DNS server does not answer as the task needs.
[[ "$(dig +short @10.53.0.53 probe.starfleet.lab A)" == "$probe_ipv4" ]]
[[ "$(dig +short @10.53.0.53 starfleet.lab MX)" == "10 $mail_host.starfleet.lab." ]]
