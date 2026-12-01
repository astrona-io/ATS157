# Prerequisites

Use astrona and a terminal. Every command runs in a shell on the lab VM (virtual machine), not on your own computer.

Open a shell on the lab VM and move into the lab folder:

```sh
astrona ssh astro-ats-157-lab-010-04-01
cd ~/trace-157-010-04-01
```

You are logged in as the `student` user, who can use `sudo`. The VM runs Ubuntu 24.04 with `dig` 9.18. A lab DNS hierarchy (CoreDNS) runs on the interface `lab-dns`: a root server, a server for `lab.` and a server for `starfleet.lab.`, plus a lab DNS server on `10.53.0.53` that holds all three zones. The editor `nano` is installed.
