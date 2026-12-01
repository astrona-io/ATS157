# A Lookup Step By Step

Knowing that DNS is a tree does not yet explain how your host finds `relay.starfleet.lab`. Your host does not know the server of `starfleet.lab`, and it should not have to. This page follows one query from a program to the authoritative server, and shows how the cache makes the second query faster.

## The two kinds of query

A recursive query asks a server: "find the final answer for me, however many steps it takes". Programs and stub resolvers send recursive queries. A recursive resolver is a DNS server that accepts them and does the work: it asks other servers until it has the answer. Home routers, internet providers and public services such as the ones at `8.8.8.8` or `1.1.1.1` run recursive resolvers.

An iterative query asks: "tell me what you know". An authoritative server answers with the record if it has it. If it does not, it answers with a referral: the NS records of the zone that knows more. The recursive resolver then asks that zone's server.

## One lookup, four steps

Here is what happens when a program asks for `relay.starfleet.lab` and nobody has asked before:

1. The program asks the stub resolver, which sends a recursive query to the recursive resolver.
2. The recursive resolver asks a root server. The root server does not know the host, so it sends a referral to the servers of `lab.`.
3. The resolver asks `ns1.nic.lab`. It sends a referral to the servers of `starfleet.lab.`.
4. The resolver asks `ns1.starfleet.lab`. This server is authoritative for the zone, so it answers with the A record `192.168.157.30`. The resolver passes the answer back to the program.

![Diagram: a program asks the recursive resolver; the resolver asks the root server, then the lab server, then the starfleet.lab server, and gets a referral, a referral and the final answer; then it returns the answer to the program](images/lookup-flow.svg)

The recursive resolver knows where to start because it ships with a list of the root servers and their addresses, called the root hints.

## TTL and the cache

Doing all four steps for every query would be slow and would put a heavy load on the root servers. So every record carries a TTL (time to live): the number of seconds that a resolver may keep the record in its cache and reuse it without asking again.

The `+noall +answer` options make `dig` print only the answer lines. The second column is the TTL. Ask your host's resolver for `relay.starfleet.lab`:

```sh
dig +noall +answer relay.starfleet.lab
```

```text
relay.starfleet.lab.	300	IN	A	192.168.157.30
```

The record has a TTL of 300 seconds, five minutes. `IN` means the internet class, and `A` is the record type. Wait a few seconds and ask again:

```sh
dig +noall +answer relay.starfleet.lab
```

```text
relay.starfleet.lab.	292	IN	A	192.168.157.30
```

The TTL went down. The local resolver `systemd-resolved` kept the record in its cache and answered from there; it counts down the seconds that are left. The numbers on your playground depend on how many seconds you waited. When the TTL reaches zero, the resolver drops the record and asks the DNS server again.

Now ask the lab DNS server directly, which skips the cache of your host:

```sh
dig +noall +answer @10.53.0.53 relay.starfleet.lab
```

```text
relay.starfleet.lab.	300	IN	A	192.168.157.30
```

The DNS server holds the zone itself, so it always answers with the full TTL of 300 seconds. None of these commands changes anything.

> [!TIP]
> **Why this matters for Cloud Native:** caches explain many "it still goes to the old address" problems. After you move a Service or change a record, clients keep the old answer until its TTL runs out. Short TTLs make changes appear sooner; long TTLs reduce the load on the DNS servers.

You now know how a recursive resolver follows referrals from the root to the authoritative server, and how the TTL lets resolvers cache an answer for a set time. With these ideas, a DNS answer is no longer a mystery: it is one record, from one zone, that someone may have cached.

## Common pitfalls

> [!WARNING]
> - An authoritative server does not search the tree for you. Asked about a name outside its zone, it gives a referral or no answer, not the address.
> - A cached answer can be out of date for up to its TTL. To see what the zone holds now, ask the authoritative server directly with `dig @<server>`.
> - The TTL in a cached answer counts down. A smaller number than the one in the zone means the answer came from a cache.
