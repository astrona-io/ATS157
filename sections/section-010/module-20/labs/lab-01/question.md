# Read The Records Of A Zone

The station's DNS zone `starfleet.lab` was updated, and the operations team needs a few values from it. A lab DNS server answers for the zone on `10.53.0.53`. Your work folder is `~/records-157-010-02-01`.

1. In `answers.txt` in your work folder, write the IPv4 address of `probe.starfleet.lab` on a line `a=<address>`.
2. In the same file, write the IPv6 address of `probe.starfleet.lab` on a line `aaaa=<address>`.
3. In the same file, write the name that `console.starfleet.lab` is an alias for on a line `cname=<name>`.
4. In the same file, write the name of the mail server of `starfleet.lab` on a line `mx=<name>`, without the preference number.

You are done when `astrona submit --watch` shows every check passing. Read every value from the lab DNS server, and do not change the DNS settings of the VM.
