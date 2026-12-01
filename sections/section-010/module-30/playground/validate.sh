#!/usr/bin/env bash
# Checks that the example state is in place. Grades nothing.
set -euo pipefail
systemctl is-active --quiet coredns
[[ "$(dig +short @10.53.0.53 bridge.starfleet.lab)" == 192.168.157.10 ]]
[[ "$(dig +short @10.53.0.1 . NS)" == a.root-servers.lab. ]]
[[ "$(dig +short @10.53.0.53 starfleet.lab MX)" == "10 mail.starfleet.lab." ]]
