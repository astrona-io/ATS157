# Prerequisites

Use astrona and a terminal. Every command runs in a shell on the lab VM (virtual machine), not on your own computer.

Open a shell on the lab VM and move into the lab folder:

```sh
astrona ssh astro-ats-157-lab-010-03-01
cd ~/resolver-157-010-03-01
```

You are logged in as the `student` user, who can use `sudo`. The VM runs Ubuntu 24.04 with `dig` 9.18 and `systemd-resolved`. A lab DNS server (CoreDNS) answers on `10.53.0.53` for the zone `starfleet.lab`. The editor `nano` is installed. The work folder is empty; the task changes files under `/etc`.
