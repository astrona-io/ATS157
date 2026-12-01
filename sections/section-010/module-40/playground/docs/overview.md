# Guided Practice: Follow A Lookup Through The Hierarchy

This is a playground, not a lab. Nothing is graded. Use it to follow the commands on the module pages and to trace any name of the lab zone.

## Starting state

The virtual machine runs Ubuntu 24.04 with `dig` 9.18. You are logged in as the user `student`, who can use `sudo`. A lab DNS server (CoreDNS) runs on the interface `lab-dns` and answers on four addresses:

| Address | Server | Zone |
| --- | --- | --- |
| `10.53.0.1` | `a.root-servers.lab` | the root `.` |
| `10.53.0.2` | `ns1.nic.lab` | `lab.` |
| `10.53.0.3` | `ns1.starfleet.lab` | `starfleet.lab.` |
| `10.53.0.53` | lab DNS server | all three zones |

The local resolver `systemd-resolved` sends every name that ends in `.lab` to `10.53.0.53`. The zone `starfleet.lab.` holds the hosts `bridge` (`192.168.157.10` and `2001:db8:157::10`), `scout` (`192.168.157.20`), `relay` (`192.168.157.30`) and `mail` (`192.168.157.25`), the alias `www` for `bridge`, and an MX, a TXT, an NS and an SOA record.

## Suggested exercises

1. Ask the root server `@10.53.0.1` for `relay.starfleet.lab` and find the referral and the glue record.
2. Ask `@10.53.0.2` the same question with `+norecurse` and find the next referral.
3. Ask `@10.53.0.3` and find the `aa` flag in the answer.
4. Trace `relay.starfleet.lab` with `dig +trace @10.53.0.53` and name the server of each step.
5. Trace `www.starfleet.lab` and `ghost.starfleet.lab` and compare the last step.

Always trace with `@10.53.0.53`. Without it, `dig +trace` starts at the root servers of the internet, which do not know the zone `lab.`.
