# Trace A Lookup Through The Hierarchy

The name servers of the lab hierarchy were moved to new addresses, and the station's logs need the path that a lookup for `beacon.starfleet.lab` takes now. The lab DNS server `10.53.0.53` knows the lab root. Your work folder is `~/trace-157-010-04-01`.

1. In `report.txt` in your work folder, write the address of the name server that answers for the zone `lab.` on a line `lab=<address>`.
2. In the same file, write the address of the name server that answers for the zone `starfleet.lab.` on a line `starfleet=<address>`.
3. In the same file, write the IPv4 address of `beacon.starfleet.lab` on a line `beacon=<address>`.

You are done when `astrona submit --watch` shows every check passing. Read every value from the lab hierarchy, and do not change the DNS settings of the VM.
