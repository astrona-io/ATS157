# Guided Practice: How DNS Works

This is a playground, not a lab. Nothing is graded. Use it to follow the commands on the module pages and to ask the lab DNS hierarchy any question you like.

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

1. Turn `bridge.starfleet.lab` into an address with `getent hosts` and with `dig +short`, and explain why the answers differ.
2. Ask for the name servers of the root, of `lab.` and of `starfleet.lab` with `dig +short @10.53.0.53 <zone> NS`.
3. Run `dig +noall +answer relay.starfleet.lab` twice, a few seconds apart, and watch the TTL count down.
4. Ask `@10.53.0.53` for the same name and compare the TTL.
5. Ask the root server `@10.53.0.1` for `relay.starfleet.lab` and find the referral in the authority section.

The commands only ask questions. If you change the DNS settings and lose the lab names, end the playground and start it again.
