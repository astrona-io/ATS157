# Follow A Lookup Through The Hierarchy Playground

Author README for the ungraded playground. The guide is in `docs/overview.md`.

The playground runs one QEMU VM from the `24.04-cks` image of
[qcow2-base-image](https://github.com/astrona-io/qcow2-base-image). The image
reference is set once, in `config.yaml`. `bootstrap/setup.sh` runs inside the
VM as the `astrona` user; the helper functions of
`scripts/ci/lab-files/vm-helpers.sh` are inlined, because astrona copies only
this file into the VM.

The setup installs CoreDNS 1.15.0 (downloaded from the CoreDNS release page on
GitHub and checked against its SHA-256) and runs a small lab DNS hierarchy on
the dummy interface `lab-dns`: the root zone on `10.53.0.1`
(`a.root-servers.lab`), the zone `lab.` on `10.53.0.2` (`ns1.nic.lab`), the
zone `starfleet.lab.` on `10.53.0.3` (`ns1.starfleet.lab`) and all three
zones again on the lab resolver address `10.53.0.53`. A systemd-resolved
drop-in (`/etc/systemd/resolved.conf.d/lab-dns.conf`) sends every name under
`lab.` to `10.53.0.53`. The zone `starfleet.lab.` has fixed records, so the
outputs match the module pages, and the start fails when
`bridge.starfleet.lab` does not resolve.

The learner logs in as `student` with `astrona ssh astro-ats-157-playground-010-04`.
`validate.sh` only checks the example state; the playground grades nothing.

Not run end to end yet: the outputs on the pages were captured with the same
tool versions in an Ubuntu 24.04 container, in a network namespace built like
the VM.
