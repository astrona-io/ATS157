# Guided Practice: DNS Record Types

This is a playground, not a lab. Nothing is graded. Use it to follow the commands on the module pages and to read every record type of the lab zone.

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

1. Run `dig @10.53.0.53 bridge.starfleet.lab` and find the status, the flags, the question, the answer and the server that answered.
2. Ask for the AAAA record of `bridge.starfleet.lab`.
3. Follow the alias `www.starfleet.lab` to its target and its address.
4. Find the mail server of `starfleet.lab` and its address.
5. Read the TXT, NS and SOA records of `starfleet.lab`.
6. Ask for `ghost.starfleet.lab`, a name that does not exist, and read the status.

The commands only ask questions; nothing changes on the machine.
