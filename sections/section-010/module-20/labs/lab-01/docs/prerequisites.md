# Prerequisites

Use astrona and a terminal. Every command runs in a shell on the lab VM (virtual machine), not on your own computer.

Open a shell on the lab VM and move into the lab folder:

```sh
astrona ssh astro-ats-157-lab-010-02-01
cd ~/records-157-010-02-01
```

You are logged in as the `student` user, who can use `sudo`. The VM runs Ubuntu 24.04 with `dig` 9.18. A lab DNS server (CoreDNS) answers on `10.53.0.53` for the zone `starfleet.lab`, and the local resolver sends every name that ends in `.lab` to it. The editor `nano` is installed.
