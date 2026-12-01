# Reading dig Output

`dig +short` prints only the answer, which is enough when everything works. When something fails, you need the rest: which server answered, whether the name exists, and whether the answer came from a cache. This page takes one full `dig` answer apart.

## Ask a DNS server directly

`dig` (domain information groper) sends one DNS query and prints the whole answer. Without `@`, it asks the DNS server named in `/etc/resolv.conf`. With `@<address>`, it asks that server. Ask the lab DNS server for `bridge.starfleet.lab`:

```sh
dig @10.53.0.53 bridge.starfleet.lab
```

```text

; <<>> DiG 9.18.39-0ubuntu0.24.04.9-Ubuntu <<>> @10.53.0.53 bridge.starfleet.lab
; (1 server found)
;; global options: +cmd
;; Got answer:
;; ->>HEADER<<- opcode: QUERY, status: NOERROR, id: 44997
;; flags: qr aa rd; QUERY: 1, ANSWER: 1, AUTHORITY: 1, ADDITIONAL: 1
;; WARNING: recursion requested but not available

;; OPT PSEUDOSECTION:
; EDNS: version: 0, flags:; udp: 1232
;; QUESTION SECTION:
;bridge.starfleet.lab.		IN	A

;; ANSWER SECTION:
bridge.starfleet.lab.	300	IN	A	192.168.157.10

;; AUTHORITY SECTION:
starfleet.lab.		300	IN	NS	ns1.starfleet.lab.

;; Query time: 0 msec
;; SERVER: 10.53.0.53#53(10.53.0.53) (UDP)
;; WHEN: Tue Dec 01 12:17:44 UTC 2026
;; MSG SIZE  rcvd: 129
```

The `id`, the query time and the date are different on your playground. Lines that start with `;` are comments from `dig`; the other lines are records.

![Diagram: the sections of a dig answer from top to bottom: the header with status and flags, the question, the answer with the records, the authority section with the name servers, and the footer with the server that answered](images/dig-sections.svg)

## The header and the flags

The header line shows the `status` of the answer. `NOERROR` means the server found the name. The `flags` line says what kind of answer this is:

- `qr` (query response): this message is an answer.
- `aa` (authoritative answer): the server holds the zone itself; the answer did not come from a cache.
- `rd` (recursion desired): `dig` asked for a recursive lookup.
- `ra` (recursion available): the server does recursive lookups. It is missing here, so `dig` prints the warning "recursion requested but not available". The lab DNS server only answers for its own zones.

The same line counts the records in each section. The answer section holds the record you asked for: name, TTL, class `IN`, type `A` and the IPv4 address. The authority section names the server of the zone. The footer names the server that answered, on port 53 over UDP.

## The same query through the local resolver

Now leave out `@`, so `dig` asks the local resolver `systemd-resolved` on `127.0.0.53`. The output below is shortened to the header and the answer:

```sh
dig bridge.starfleet.lab
```

```text
;; ->>HEADER<<- opcode: QUERY, status: NOERROR, id: 57089
;; flags: qr rd ra; QUERY: 1, ANSWER: 1, AUTHORITY: 1, ADDITIONAL: 1
;; ANSWER SECTION:
bridge.starfleet.lab.	292	IN	A	192.168.157.10
;; SERVER: 127.0.0.53#53(127.0.0.53) (UDP)
```

The flags changed. `ra` is set, because the local resolver does recursive lookups. `aa` is gone, because the local resolver is not authoritative for the zone; it asked another server. The TTL of 292 shows that the answer came from its cache.

## Ask for a record type

By default, `dig` asks for an A record. Put the type after the name to ask for another one. The AAAA record holds the IPv6 address:

```sh
dig +short bridge.starfleet.lab AAAA
```

```text
2001:db8:157::10
```

`bridge` has both an A and an AAAA record. A program that can use IPv6 usually asks for both and tries the IPv6 address first.

## A name that does not exist

Ask for a name that is not in the zone. The output is shortened to the header and the authority section:

```sh
dig ghost.starfleet.lab
```

```text
;; ->>HEADER<<- opcode: QUERY, status: NXDOMAIN, id: 11788
;; flags: qr rd ra; QUERY: 1, ANSWER: 0, AUTHORITY: 1, ADDITIONAL: 1
;; AUTHORITY SECTION:
starfleet.lab.		300	IN	SOA	ns1.starfleet.lab. hostmaster.starfleet.lab. 2026120101 7200 3600 1209600 300
```

`NXDOMAIN` (non-existent domain) means the name does not exist at all. The answer section is empty, and the authority section holds the SOA record of the zone, which tells resolvers how long they may cache this "no" answer. `dig +short` prints nothing in this case, so read the status when an answer is empty.

A different case is `NOERROR` with `ANSWER: 0`: the name exists, but it has no record of the type you asked for. For example, `scout.starfleet.lab` has an A record but no AAAA record.

> [!TIP]
> **Why this matters for Cloud Native:** `NXDOMAIN` for a Kubernetes Service name usually means a typing mistake in the name or the namespace, or a Service that does not exist. A timeout instead of an answer points to the DNS server or the network.

You now read a full `dig` answer: the status and flags in the header, the question, the records in the answer, the authority section and the server in the footer. You also know how to ask for one record type, and how to tell a missing name from a missing record.

## Common pitfalls

> [!WARNING]
> - `dig +short` prints nothing both for `NXDOMAIN` and for a name without a record of that type. Run `dig` without `+short` to see the status.
> - Without `@`, `dig` asks the local resolver, which may answer from its cache. Use `@<server>` to see what the server itself holds.
> - The type goes after the name: `dig bridge.starfleet.lab AAAA`. A word that `dig` does not know as a type is taken as another name to look up.
