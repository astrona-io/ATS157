# The DNS Hierarchy

The internet has hundreds of millions of names, and they change every minute. No single server could store them all or answer every query. DNS solves this by splitting the names into a tree and handing each branch to the people who own it. This page shows that tree and the servers that answer for each part of it.

## The tree of names

DNS names form a tree, with the root at the top. The root has no name; it is the final dot of a fully qualified name. Below the root are the top-level domains (TLDs), such as `com`, `org`, `dk`, and the lab-only `lab` on your playground. Below each top-level domain are the domains that people and companies register, such as `starfleet.lab`. Each of those can hold host names such as `bridge.starfleet.lab`, or more levels below them.

![Diagram: the DNS tree on the playground. The root at the top, the top-level domain lab below it, the domain starfleet.lab below that, and the hosts bridge, scout and relay at the bottom. Each level has its own name server.](images/dns-hierarchy.svg)

## Zones and authoritative servers

A zone is the part of the tree that one administrator manages, stored as one set of records. The root zone holds the top of the tree. The `lab.` zone holds the names directly under `lab`. The `starfleet.lab.` zone holds `bridge`, `scout`, `relay` and the other names of that domain.

An authoritative server is a DNS server that holds the records of a zone and gives the final answer for the names in it. Each zone names its authoritative servers in NS records (name server records). On your playground, three authoritative servers run on three addresses of one lab interface:

| Zone | Name server | Address |
| --- | --- | --- |
| `.` (root) | `a.root-servers.lab` | `10.53.0.1` |
| `lab.` | `ns1.nic.lab` | `10.53.0.2` |
| `starfleet.lab.` | `ns1.starfleet.lab` | `10.53.0.3` |

A fourth address, `10.53.0.53`, is the lab DNS server that your host asks. It holds a copy of all three zones, so it can answer any `.lab` name in one step.

## Ask for the name servers of a zone

`dig` can ask for the NS records of a zone. The `@10.53.0.53` part sends the query to the lab DNS server, and `NS` after the name asks for name server records instead of an address. Start at the root, written as a single dot:

```sh
dig +short @10.53.0.53 . NS
```

```text
a.root-servers.lab.
```

Now ask for the name server of the top-level domain `lab.`:

```sh
dig +short @10.53.0.53 lab. NS
```

```text
ns1.nic.lab.
```

And for the domain `starfleet.lab`:

```sh
dig +short @10.53.0.53 starfleet.lab NS
```

```text
ns1.starfleet.lab.
```

Each level of the tree has its own name server. On the internet, the root zone has thirteen names for its root servers, `a.root-servers.net` to `m.root-servers.net`, and each top-level domain has its own set of servers. The commands only ask questions and change nothing.

## Delegation

A parent zone does not store the records of its children. Instead, it stores NS records that point to the name servers of the child zone. This is called delegation: the parent hands the authority for a part of the tree to another server. The root zone delegates `lab.` to `ns1.nic.lab`, and the `lab.` zone delegates `starfleet.lab.` to `ns1.starfleet.lab`.

Delegation is why DNS scales. The owners of `starfleet.lab` can add a host at any time on their own server, and nobody at the root or at `lab.` needs to change anything.

> [!TIP]
> **Why this matters for Cloud Native:** a Kubernetes cluster runs its own DNS server (usually CoreDNS, the same server as on your playground). It is authoritative for the zone `cluster.local`, where every Service gets a name.

You now know that DNS names form a tree, that each zone has authoritative servers named in NS records, and that a parent zone delegates each child zone to its own servers. The next page follows one query through this tree.

## Common pitfalls

> [!WARNING]
> - A zone and a domain are not always the same thing. A domain is a branch of the tree; a zone is the part of it that one server set holds, without the child zones it delegates.
> - The root is written as a single dot. `dig . NS` asks for the root servers; `dig NS` without a name does the same.
> - The NS records of a zone hold names of servers, not addresses. A resolver must still find the address of each server name.
