# Starting Environment

The lab VM runs Ubuntu 24.04 with `dig` 9.18 and `systemd-resolved`. A lab DNS server (CoreDNS) answers on `10.53.0.53` for the zone `starfleet.lab`. The local resolver is set up to ask the wrong server, so names under `.lab` do not resolve, and `/etc/hosts` has an old address for `relay.starfleet.lab`. The addresses of `scout` and `relay` in DNS are different in every attempt. The work folder `~/resolver-157-010-03-01` is empty.

Add a name to `/etc/hosts`, fix the resolver settings, and remove the old entry.
