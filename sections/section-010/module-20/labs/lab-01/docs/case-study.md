# Starting Environment

The lab VM runs Ubuntu 24.04 with `dig` 9.18. A lab DNS server (CoreDNS) answers on `10.53.0.53` for the zone `starfleet.lab`, and the local resolver sends every name that ends in `.lab` to it. The records of `probe`, `console` and the mail server of the zone are different in every attempt. The work folder `~/records-157-010-02-01` is empty.

Read four records of the zone with `dig` and write their values to an answer file.
