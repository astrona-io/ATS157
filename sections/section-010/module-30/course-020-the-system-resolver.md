# The System Resolver

When a name is not in `/etc/hosts`, the host sends a DNS query. But to which server? On Ubuntu, the answer is not in one simple file. A local service, `systemd-resolved`, collects DNS servers from several places and picks one for each name. This page shows how to read its settings, how to change them, and how to spot a resolver that asks the wrong server.

## /etc/resolv.conf points to a local stub

Programs read the address of their DNS server from `/etc/resolv.conf`. On Ubuntu, that file is a symbolic link (a file that points to another file):

```sh
ls -l /etc/resolv.conf
```

```text
lrwxrwxrwx. 1 root root 39 Dec  1 12:12 /etc/resolv.conf -> ../run/systemd/resolve/stub-resolv.conf
```

The date differs on your playground. Read the lines that are not comments:

```sh
grep -v '^#' /etc/resolv.conf
```

```text

nameserver 127.0.0.53
options edns0 trust-ad
search .
```

The only DNS server is `127.0.0.53`, the stub listener of `systemd-resolved` on the loopback interface. Every query goes there first. `systemd-resolved` writes this file itself, so do not edit it; your changes would be lost.

> [!NOTE]
> Fedora also uses `systemd-resolved` and the same symbolic link. On RHEL 9, `/etc/resolv.conf` is a normal file that NetworkManager writes, with the real DNS servers on `nameserver` lines; change them with `nmcli`, not in the file.

## Read the settings with resolvectl

`resolvectl` shows and changes the settings of `systemd-resolved`. `resolvectl status` prints the global settings and then one block for each network interface. The output below is shortened to the global block:

```sh
resolvectl status
```

```text
Global
         Protocols: -LLMNR -mDNS -DNSOverTLS DNSSEC=no/unsupported
  resolv.conf mode: stub
Current DNS Server: 10.53.0.53
       DNS Servers: 10.53.0.53
        DNS Domain: ~lab
```

`DNS Servers` lists the global DNS servers. `DNS Domain: ~lab` is a routing domain: the `~` means "send names that end in `lab` to these servers". Names that do not match go to the DNS servers of the network card, which it got from DHCP (Dynamic Host Configuration Protocol). The blocks for the interfaces below, which this output leaves out, show those servers, and they differ from machine to machine.

`resolvectl query` looks up a name through `systemd-resolved` and says where the answer came from:

```sh
resolvectl query scout.starfleet.lab
```

```text
scout.starfleet.lab: 192.168.157.20                         -- link: lab-dns

-- Information acquired via protocol DNS in 6.7ms.
-- Data is authenticated: no; Data was acquired via local or encrypted transport: no
-- Data from: network
```

`Data from: network` means a DNS server answered. For a name from `/etc/hosts`, this line says `synthetic`, and for a cached answer, `cache`.

## Where the setting comes from

The global settings are in `/etc/systemd/resolved.conf` and in drop-in files: small extra files in `/etc/systemd/resolved.conf.d/` that override it. Your playground has one:

```sh
cat /etc/systemd/resolved.conf.d/lab-dns.conf
```

```text
[Resolve]
DNS=10.53.0.53
Domains=~lab
```

`DNS=` sets the DNS servers and `Domains=` the routing domain. `systemd-resolved` reads these files only when it starts. After you change one, restart the service with `sudo systemctl restart systemd-resolved`.

## A resolver that asks the wrong server

Suppose someone typed `DNS=10.53.0.1` in the drop-in file and restarted the service. `10.53.0.1` is the root server of the lab: it answers, but it does no recursive lookups. Now the lookup fails:

```sh
getent hosts scout.starfleet.lab
```

The command prints nothing and returns the exit code 2. `resolvectl` shows the cause:

```sh
resolvectl query scout.starfleet.lab
```

```text
scout.starfleet.lab: resolve call failed: 'scout.starfleet.lab' does not have any RR of the requested type
```

`RR` means resource record. The server answered without a record, only with a referral to the servers of `lab.`, which `systemd-resolved` does not follow. `resolvectl dns | head -n 1` prints the global DNS server, `Global: 10.53.0.1`, and `dig +short @10.53.0.53 scout.starfleet.lab` still prints `192.168.157.20`. So DNS itself works; only the host's resolver asks the wrong server.

To fix it, open the drop-in with `sudo nano /etc/systemd/resolved.conf.d/lab-dns.conf`, set the line back to `DNS=10.53.0.53`, save, and restart the service:

```sh
sudo systemctl restart systemd-resolved
```

Now `resolvectl dns | head -n 1` prints `Global: 10.53.0.53`, and `getent hosts scout.starfleet.lab` prints `192.168.157.20  scout.starfleet.lab` again.

A restart also empties the cache. Without a restart, `sudo resolvectl flush-caches` empties the cache of `systemd-resolved`, which helps after a record changed on the server.

> [!TIP]
> **Why this matters for cloud native:** a Kubernetes Pod gets its own `/etc/resolv.conf`, with the cluster DNS Service as `nameserver`, a `search` line with names such as `default.svc.cluster.local`, and `options ndots:5`. When a Pod cannot resolve a name, read that file inside the Pod first.

You now know that programs on Ubuntu ask the stub `127.0.0.53`, that `systemd-resolved` picks the real DNS server from its settings and drop-in files, and how to read, change and check those settings with `resolvectl`.

## Common pitfalls

> [!WARNING]
> - Do not edit `/etc/resolv.conf` on Ubuntu. `systemd-resolved` writes it, and your change would be lost. Change a drop-in file instead.
> - A changed drop-in file does nothing until you run `sudo systemctl restart systemd-resolved`.
> - `dig @<server>` skips the host's resolver. A name that works with `dig @<server>` but fails with `getent` points to the resolver settings or `/etc/hosts`.
