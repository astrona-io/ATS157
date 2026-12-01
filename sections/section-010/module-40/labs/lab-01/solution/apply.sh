#!/usr/bin/env bash
# The reference solution. Runs inside the lab VM from /opt/astrona-lab, as
# the astrona user; every command the learner types runs as student.
set -euo pipefail
lab="ats-157-lab-010-04-01"
if [[ "$(cat /etc/astrona-lab 2>/dev/null)" != "$lab" ]]; then
  printf 'Refusing to run outside the lab VM %s\n' "$lab" >&2
  exit 1
fi
lab_directory="$(cd "$(dirname "$0")/.." && pwd)"
source "$lab_directory/bootstrap/helpers.sh"
workspace=/home/student/trace-157-010-04-01
# Read the servers of each step and the answer from one trace, the way the
# learner does: each block ends with ";; Received ... from <address>#53(<name>)".
trace=$(as_student dig +trace @10.53.0.53 beacon.starfleet.lab)
server_of() {
  printf '%s\n' "$trace" | sed -n "s/^;; Received .* from \([0-9.]*\)#53($1).*/\1/p" | head -n 1
}
lab_server=$(server_of ns1.nic.lab)
starfleet_server=$(server_of ns1.starfleet.lab)
beacon=$(printf '%s\n' "$trace" | awk '$1 == "beacon.starfleet.lab." && $4 == "A" {print $5}')
student_file "$workspace/report.txt" <<REPORT
lab=$lab_server
starfleet=$starfleet_server
beacon=$beacon
REPORT
