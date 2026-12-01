# Starting Environment

The lab VM runs Ubuntu 24.04 with `dig` 9.18. A lab DNS hierarchy (CoreDNS) runs on the interface `lab-dns`: a root server, a server for `lab.` and a server for `starfleet.lab.`, each on its own address, plus a lab DNS server on `10.53.0.53` that holds all three zones. The addresses of the three servers and of `beacon.starfleet.lab` are different in every attempt. The work folder `~/trace-157-010-04-01` is empty.

Trace a lookup through the hierarchy and write the servers on the way and the answer to a report file.
