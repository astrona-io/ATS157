#!/usr/bin/env bash
# The reference solution. Runs inside the lab VM from /opt/astrona-lab, as
# the astrona user; every command the learner types runs as student.
set -euo pipefail
lab="ats-157-lab-010-02-01"
if [[ "$(cat /etc/astrona-lab 2>/dev/null)" != "$lab" ]]; then
  printf 'Refusing to run outside the lab VM %s\n' "$lab" >&2
  exit 1
fi
lab_directory="$(cd "$(dirname "$0")/.." && pwd)"
source "$lab_directory/bootstrap/helpers.sh"
workspace=/home/student/records-157-010-02-01
ipv4=$(as_student dig +short @10.53.0.53 probe.starfleet.lab A)
ipv6=$(as_student dig +short @10.53.0.53 probe.starfleet.lab AAAA)
alias_target=$(as_student dig +short @10.53.0.53 console.starfleet.lab CNAME)
mail_host=$(as_student dig +short @10.53.0.53 starfleet.lab MX | awk '{print $2}')
student_file "$workspace/answers.txt" <<ANSWERS
a=$ipv4
aaaa=$ipv6
cname=$alias_target
mx=$mail_host
ANSWERS
