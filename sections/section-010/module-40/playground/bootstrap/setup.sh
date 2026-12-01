#!/usr/bin/env bash
# Runs inside the playground VM as the astrona user (Follow A Lookup Through The Hierarchy). astrona copies
# only this file into the VM, so the helper functions are inlined below.
set -euo pipefail
getent passwd student >/dev/null || { printf 'The VM has no student user\n' >&2; exit 1; }

# Helper functions from scripts/ci/lab-files/vm-helpers.sh.
student_home=/home/student

coredns_version=1.15.0
coredns_sha256_amd64=2495c5b8f3fab6d0a336c397f1227b75406d86e6ec7125744a29df9e936ab8cd
coredns_sha256_arm64=73a5bf107c9791d57741ccd59ad138ab00bcd5bb3f62e2e28c999f5c047334a4

# Run a command as student, with student's HOME.
as_student() {
  sudo -u student -H "$@"
}

# Write standard input to a file that student owns, creating its folders:
# student_file <path> [mode]
student_file() {
  local path="$1" mode="${2:-0644}"
  as_student mkdir -p "$(dirname "$path")"
  as_student tee "$path" >/dev/null
  as_student chmod "$mode" "$path"
}

# Write standard input to a file that root owns: root_file <path> [mode]
root_file() {
  local path="$1" mode="${2:-0644}"
  sudo mkdir -p "$(dirname "$path")"
  sudo tee "$path" >/dev/null
  sudo chmod "$mode" "$path"
}

install_coredns() {
  local arch checksum
  if [[ "$(coredns -version 2>/dev/null | head -n 1)" != "CoreDNS-$coredns_version" ]]; then
    case "$(dpkg --print-architecture)" in
      amd64) arch=amd64 checksum="$coredns_sha256_amd64" ;;
      arm64) arch=arm64 checksum="$coredns_sha256_arm64" ;;
      *) printf 'Unsupported architecture for CoreDNS\n' >&2; return 1 ;;
    esac
    curl -fsSL --retry 5 -o /tmp/coredns.tgz \
      "https://github.com/coredns/coredns/releases/download/v$coredns_version/coredns_${coredns_version}_linux_$arch.tgz"
    echo "$checksum  /tmp/coredns.tgz" | sha256sum -c --quiet -
    sudo tar -xzf /tmp/coredns.tgz -C /usr/local/bin coredns
    rm -f /tmp/coredns.tgz
  fi
  getent passwd coredns >/dev/null ||
    sudo useradd --system --no-create-home --shell /usr/sbin/nologin coredns
  sudo mkdir -p /etc/coredns
}

# Give the dummy interface lab-dns the addresses the lab DNS servers listen
# on, now and after a reboot: dns_addresses <address/prefix>...
dns_addresses() {
  local address
  {
    printf '[NetDev]\nName=lab-dns\nKind=dummy\n'
  } | root_file /etc/systemd/network/10-lab-dns.netdev
  {
    printf '[Match]\nName=lab-dns\n\n[Network]\n'
    for address in "$@"; do
      printf 'Address=%s\n' "$address"
    done
  } | root_file /etc/systemd/network/10-lab-dns.network
  sudo ip link add lab-dns type dummy 2>/dev/null || true
  for address in "$@"; do
    sudo ip address replace "$address" dev lab-dns
  done
  sudo ip link set lab-dns up
}

# Start CoreDNS with /etc/coredns/Corefile as the systemd service coredns.
start_coredns() {
  root_file /etc/systemd/system/coredns.service <<'UNIT'
[Unit]
Description=CoreDNS, the lab DNS server
After=network-online.target

[Service]
User=coredns
AmbientCapabilities=CAP_NET_BIND_SERVICE
ExecStart=/usr/local/bin/coredns -conf /etc/coredns/Corefile
Restart=always

[Install]
WantedBy=multi-user.target
UNIT
  sudo systemctl daemon-reload
  sudo systemctl enable --quiet coredns
  sudo systemctl restart coredns
  local attempt
  for attempt in $(seq 1 30); do
    if dig +time=1 +tries=1 @"${1:-10.53.0.1}" . SOA >/dev/null 2>&1; then
      return 0
    fi
    sleep 1
  done
  printf 'The lab DNS server did not start\n' >&2
  return 1
}

# --- The playground -------------------------------------------------------
# The lab DNS hierarchy: a root server, a server for the top-level domain
# lab. and a server for starfleet.lab., all in one CoreDNS process, each on
# its own address of the dummy interface lab-dns. The lab resolver address
# 10.53.0.53 answers from the same three zones; systemd-resolved sends every
# name under lab. there (lab_resolver). write_hierarchy <root> <lab> <starfleet>
write_hierarchy() {
  local root_ip="$1" tld_ip="$2" auth_ip="$3" zone
  root_file /etc/coredns/root.zone <<ZONE
\$ORIGIN .
\$TTL 3600
@                   IN SOA  a.root-servers.lab. hostmaster.starfleet.lab. 2026120101 7200 3600 1209600 3600
@                   IN NS   a.root-servers.lab.
lab.                IN NS   ns1.nic.lab.
a.root-servers.lab. IN A    $root_ip
ns1.nic.lab.        IN A    $tld_ip
ZONE
  root_file /etc/coredns/lab.zone <<ZONE
\$ORIGIN lab.
\$TTL 3600
@                   IN SOA  ns1.nic.lab. hostmaster.starfleet.lab. 2026120101 7200 3600 1209600 3600
@                   IN NS   ns1.nic.lab.
ns1.nic             IN A    $tld_ip
a.root-servers      IN A    $root_ip
starfleet           IN NS   ns1.starfleet.lab.
ns1.starfleet       IN A    $auth_ip
ZONE
  root_file /etc/coredns/Corefile <<CONF
. {
    bind $root_ip
    file /etc/coredns/root.zone
    errors
}
lab {
    bind $tld_ip
    file /etc/coredns/lab.zone
    errors
}
starfleet.lab {
    bind $auth_ip
    file /etc/coredns/starfleet.lab.zone
    errors
}
CONF
  for zone in . lab starfleet.lab; do
    printf '%s {\n    bind 10.53.0.53\n    file /etc/coredns/%s.zone\n    errors\n}\n' \
      "$zone" "$([[ $zone == . ]] && echo root || echo "$zone")"
  done | sudo tee -a /etc/coredns/Corefile >/dev/null
}

# Send every name under lab. to the lab resolver 10.53.0.53, now and after a
# reboot. Other names keep the DNS server of the network card.
lab_resolver() {
  printf '[Resolve]\nDNS=10.53.0.53\nDomains=~lab\n' |
    root_file /etc/systemd/resolved.conf.d/lab-dns.conf
  sudo systemctl restart systemd-resolved
}

# The lab DNS hierarchy with fixed addresses, so the outputs match the module
# pages: the root server on 10.53.0.1, ns1.nic.lab on 10.53.0.2,
# ns1.starfleet.lab on 10.53.0.3 and the lab resolver on 10.53.0.53.
install_coredns
dns_addresses 10.53.0.1/24 10.53.0.2/24 10.53.0.3/24 10.53.0.53/24
write_hierarchy 10.53.0.1 10.53.0.2 10.53.0.3
root_file /etc/coredns/starfleet.lab.zone <<'ZONE'
$ORIGIN starfleet.lab.
$TTL 300
@        IN SOA   ns1 hostmaster 2026120101 7200 3600 1209600 300
@        IN NS    ns1
@        IN MX    10 mail
@        IN TXT   "v=spf1 mx -all"
ns1      IN A     10.53.0.3
bridge   IN A     192.168.157.10
bridge   IN AAAA  2001:db8:157::10
scout    IN A     192.168.157.20
relay    IN A     192.168.157.30
mail     IN A     192.168.157.25
www      IN CNAME bridge
ZONE
start_coredns
lab_resolver
# Fail the start when the names do not resolve as the pages show.
for attempt in $(seq 1 15); do
  [[ "$(dig +short bridge.starfleet.lab)" == 192.168.157.10 ]] && break
  sleep 1
done
[[ "$(dig +short bridge.starfleet.lab)" == 192.168.157.10 ]]
[[ "$(dig +short @10.53.0.53 www.starfleet.lab | tail -n 1)" == 192.168.157.10 ]]
