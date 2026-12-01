# Guided Practice: Local Names And The Resolver

This is a playground, not a lab. Nothing is graded. Use it to follow the commands on the module pages, to add names to `/etc/hosts` and to change the resolver settings without risk.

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

1. Read the `hosts` line of `/etc/nsswitch.conf` and the file `/etc/hosts`.
2. Add `192.168.157.40 console.starfleet.lab` to `/etc/hosts` with `sudo nano`, then compare `getent hosts console.starfleet.lab` and `dig +short @10.53.0.53 console.starfleet.lab`. Remove the line again.
3. Read `/etc/resolv.conf` and run `resolvectl status`, `resolvectl dns` and `resolvectl domain`.
4. Look up a name with `resolvectl query scout.starfleet.lab`.
5. Change `DNS=` in `/etc/systemd/resolved.conf.d/lab-dns.conf` to `10.53.0.1`, restart `systemd-resolved` and try `getent hosts scout.starfleet.lab`. Set it back to `10.53.0.53` and restart again.

Keep a backup before you change a file: `sudo cp /etc/hosts /etc/hosts.bak`. If the names stop working and you cannot fix them, end the playground and start it again.
