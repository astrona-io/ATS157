# Names And Addresses

A host on a network has an IP address such as `192.168.157.10`. Packets travel to that number, not to a name. But people cannot remember many numbers, and addresses change when a server moves. This page shows how a host turns a name into an address, and introduces the words you need for the rest of DNS.

## Turn a name into an address

Your playground knows the name `bridge.starfleet.lab`. The command `getent hosts` asks the operating system for the address of a name, in the same way that every program does:

```sh
getent hosts bridge.starfleet.lab
```

```text
2001:db8:157::10 bridge.starfleet.lab
```

The answer is an IPv6 address. The name has both an IPv6 and an IPv4 address, and `getent hosts` prints the IPv6 address when there is one. The command `dig` asks a DNS server directly and prints the IPv4 address by default. The `+short` option prints only the answer:

```sh
dig +short bridge.starfleet.lab
```

```text
192.168.157.10
```

Both commands only ask a question; they change nothing on the host. The process that answers such a question is called name resolution: turning a host name into the IP address that the network can use.

## What DNS is

DNS (Domain Name System) is the system that stores names and their addresses on many servers and answers questions about them. A DNS server is a program that answers DNS questions, usually on UDP port 53. A DNS question is called a query, and each piece of data that a DNS server stores is a record. The record that holds an IPv4 address is an A record; the record for an IPv6 address is an AAAA record.

DNS replaced one shared file of names that every host had to copy. Linux still has such a local file, `/etc/hosts`, and still reads it before it asks DNS. On the internet, though, no single file could hold every name, so DNS splits the names across many servers.

## The parts of a name

A name such as `bridge.starfleet.lab` is a domain name. It is made of labels separated by dots: `bridge`, `starfleet` and `lab`. You read it from right to left, from the most general label to the most specific one. `lab` is the top-level domain, `starfleet.lab` is a domain inside it, and `bridge` is one host inside that domain.

A fully qualified domain name (FQDN) is a name that is complete, all the way up to the top. `dig` often prints it with a dot at the end, such as `bridge.starfleet.lab.`. The final dot stands for the root of all names, the empty label at the very top. `bridge.starfleet.lab` and `bridge.starfleet.lab.` name the same host.

> [!NOTE]
> `.lab` is not a real top-level domain on the internet. This course uses it only inside your playground. The internet uses the same system with real top-level domains such as `.com`, `.org` and `.dk`.

## The resolver

A program does not talk to DNS servers itself. It asks a resolver: the part of the system that takes a name, finds its address and returns it. On a Linux host, the first resolver is a small library in every program (the stub resolver). It reads `/etc/hosts`, and if the name is not there, it sends a DNS query to a DNS server named in the system settings.

On Ubuntu 24.04, that DNS server is a local service, `systemd-resolved`, on the address `127.0.0.53`. It decides which real DNS server gets each query and keeps recent answers for a while. On your playground, it sends every name that ends in `.lab` to the lab DNS server.

> [!NOTE]
> Fedora also uses `systemd-resolved` by default. RHEL 9 does not: NetworkManager writes the address of the DNS server straight into `/etc/resolv.conf`.

> [!TIP]
> **Why this matters for Cloud Native:** in Kubernetes, a program reaches another application by its Service name, such as `web.default.svc.cluster.local`. Cluster DNS turns that name into the Service IP address. When a Pod cannot reach a Service, a failed name lookup is one of the first things to check.

You now know that a host turns names into IP addresses through a resolver, that DNS stores the records on many servers, and that a domain name is read from right to left. The next question is how DNS splits the names of the whole internet across those servers.

## Common pitfalls

> [!WARNING]
> - `getent hosts` and `dig` can print different answers for the same name: `getent` asks the operating system, which may prefer IPv6 and also reads `/etc/hosts`, while `dig` asks for an A record by default.
> - The dot at the end of `bridge.starfleet.lab.` is not a typing mistake. It marks a fully qualified name.
> - A name that does not resolve gives an error such as "unknown host", even when the network itself works. Check the name first.
