# The Hosts File

Sometimes you need a name before DNS knows it: a new server that nobody has added to the zone yet, or a test machine that only you use. Linux lets you write such names into a local file. That file also explains a puzzling problem: a name that points to an old address on one host, while DNS gives the new address everywhere else.

## The lookup order

When a program looks up a name, the C library of the system reads the `hosts` line of `/etc/nsswitch.conf` (the Name Service Switch configuration). It lists the sources to ask, in order:

```sh
grep "^hosts" /etc/nsswitch.conf
```

```text
hosts:          files dns
```

`files` means the file `/etc/hosts`; `dns` means a DNS query to the resolver. The first source that knows the name wins. If `/etc/hosts` has the name, the system never asks DNS.

> [!NOTE]
> On your playground, the line may list more sources, such as `resolve` or `myhostname`, depending on the installed packages. On Fedora and RHEL, the line usually reads `hosts: files myhostname resolve [!UNAVAIL=return] dns` or similar. `files` still comes first.

![Diagram: a program asks the stub resolver, which reads the hosts line of nsswitch.conf; first it looks in /etc/hosts, then it asks systemd-resolved on 127.0.0.53, which forwards names under lab to the lab DNS server 10.53.0.53](images/lookup-order.svg)

## The file /etc/hosts

`/etc/hosts` is a plain text file. Each line holds one IP address, then one or more names for it, separated by spaces. Look at the lines for `localhost`:

```sh
grep localhost /etc/hosts
```

```text
127.0.0.1 localhost
::1 ip6-localhost ip6-loopback
```

The file on your playground can hold more lines, for example the name of the host itself. Never remove the `127.0.0.1 localhost` line: many programs need it.

## Add a name

The host `console.starfleet.lab` is not in DNS yet. `getent hosts` looks up a name in the same order as every program, and prints nothing when it finds no answer:

```sh
getent hosts console.starfleet.lab
```

The command prints nothing and returns the exit code 2, which means "not found". Keep a copy of the file before you change it:

```sh
sudo cp /etc/hosts /etc/hosts.bak
```

Open the file in `nano` with `sudo nano /etc/hosts` and add this line at the end:

```text
192.168.157.40  console.starfleet.lab  console
```

The first name is the full name; the second is a short alias. Save with Ctrl+O and Enter, and leave `nano` with Ctrl+X. Now look up both names:

```sh
getent hosts console.starfleet.lab
```

```text
192.168.157.40  console.starfleet.lab console
```

```sh
getent hosts console
```

```text
192.168.157.40  console.starfleet.lab console
```

The change works at once; no service needs a restart.

## getent and dig answer different questions

`getent` asks the system, in the order of `nsswitch.conf`. `dig` never reads `/etc/hosts`: it sends a DNS query to a server. Ask the lab DNS server for the new name:

```sh
dig +short @10.53.0.53 console.starfleet.lab
```

The command prints nothing: the name is only in your file, not in DNS. Other hosts do not see it.

There is one surprise. On Ubuntu, `systemd-resolved` also reads `/etc/hosts` and answers DNS queries for those names on `127.0.0.53`. So `dig console.starfleet.lab` without `@` may print `192.168.157.40`, a few seconds after you saved the file. Use `dig @<server>` when you want to see only what DNS holds.

## Find an entry that is out of date

An old line in `/etc/hosts` overrides DNS, even after the server got a new address. Suppose the file has this old line for `relay`:

```text
192.168.157.99  relay.starfleet.lab
```

The system then answers from the file, while DNS holds the new address:

```sh
getent hosts relay.starfleet.lab
```

```text
192.168.157.99  relay.starfleet.lab
```

```sh
dig +short @10.53.0.53 relay.starfleet.lab
```

```text
192.168.157.30
```

When `getent` and `dig @<server>` disagree, search the file for the name with `grep -n relay /etc/hosts`, and remove the line with `sudo nano /etc/hosts`.

To undo your changes on this page, copy the backup back and remove it:

```sh
sudo cp /etc/hosts.bak /etc/hosts
sudo rm /etc/hosts.bak
```

> [!TIP]
> **Why this matters for cloud native:** Kubernetes writes `/etc/hosts` in every container, and you can add lines to it with `hostAliases` in the Pod spec. A forgotten host alias overrides cluster DNS in the same way as an old line on a host.

You now know that Linux reads `/etc/hosts` before it asks DNS, how to add a name there, and how to compare `getent` with `dig @<server>` to find a line that is out of date.

## Common pitfalls

> [!WARNING]
> - `/etc/hosts` belongs to root. Edit it with `sudo nano /etc/hosts`, or `nano` cannot save it.
> - A name in `/etc/hosts` works only on this host. Other hosts still ask DNS.
> - `getent hosts` may print an IPv6 address first when a name has one. Use `getent ahostsv4 <name>` to see only IPv4 addresses.
