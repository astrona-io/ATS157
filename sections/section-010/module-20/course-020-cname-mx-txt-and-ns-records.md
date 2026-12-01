# CNAME, MX, TXT And NS Records

An address is not the only thing people look up. A website often has a second name that points to the real host, mail for a domain must reach the right server, and other systems check text records to trust a domain. This page reads these record types in the zone `starfleet.lab`.

![Diagram: seven record types with one example each from the zone starfleet.lab: A and AAAA for addresses, CNAME for an alias, MX for the mail server, TXT for free text, NS for the name server and SOA for the settings of the zone](images/record-types.svg)

## CNAME: an alias

A CNAME record (canonical name record) says that a name is an alias for another name. The other name is the canonical name, the real one. Ask for `www.starfleet.lab`; the output is shortened to the answer section:

```sh
dig www.starfleet.lab
```

```text
;; ANSWER SECTION:
www.starfleet.lab.	300	IN	CNAME	bridge.starfleet.lab.
bridge.starfleet.lab.	300	IN	A	192.168.157.10
```

You asked for an A record, but the answer has two records. The first says that `www` is an alias for `bridge`. The DNS server then follows the alias and adds the A record of `bridge`. `dig +short` prints the same chain, one line per step:

```sh
dig +short www.starfleet.lab
```

```text
bridge.starfleet.lab.
192.168.157.10
```

The last line is the address. A name with a CNAME record has no other records, so you cannot give `www` its own A record as well.

## MX: the mail server of a domain

An MX record (mail exchanger record) names the server that takes email for a domain. It belongs to the domain, not to a host, so ask for the MX record of `starfleet.lab`:

```sh
dig +noall +answer starfleet.lab MX
```

```text
starfleet.lab.		300	IN	MX	10 mail.starfleet.lab.
```

The number `10` is the preference. When a domain has several MX records, mail servers try the lowest number first. The MX record holds a name, not an address, so look up the address of that name in a second step:

```sh
dig +short mail.starfleet.lab
```

```text
192.168.157.25
```

## TXT: free text

A TXT record (text record) holds any short text. Other systems use it to check facts about a domain. For example, an SPF record (Sender Policy Framework) is a TXT record that lists which servers may send mail for the domain, and certificate services ask you to add a TXT record to prove that you own a domain:

```sh
dig +noall +answer starfleet.lab TXT
```

```text
starfleet.lab.		300	IN	TXT	"v=spf1 mx -all"
```

This text says: only the servers in the MX records may send mail for `starfleet.lab`, and mail from any other server must be refused.

## NS and SOA: records about the zone

Two record types describe the zone itself. The NS record names the authoritative servers of the zone:

```sh
dig +noall +answer starfleet.lab NS
```

```text
starfleet.lab.		300	IN	NS	ns1.starfleet.lab.
```

The SOA record (start of authority) holds the settings of the zone. Every zone has exactly one:

```sh
dig +noall +answer starfleet.lab SOA
```

```text
starfleet.lab.		300	IN	SOA	ns1.starfleet.lab. hostmaster.starfleet.lab. 2026120101 7200 3600 1209600 300
```

The fields are, in order: the main name server; the email address of the administrator, with the first dot standing for `@` (`hostmaster@starfleet.lab`); the serial number, which goes up with every change to the zone; three timers for secondary servers (refresh, retry and expire, in seconds); and the time that resolvers may cache a "no such name" answer (300 seconds).

> [!TIP]
> **Why this matters for cloud native:** an ingress or a load balancer in the cloud usually gets a long generated host name. Teams point their own name, such as `www`, at it with a CNAME record. When the ingress moves, only the CNAME target changes.

You can now read the common record types of a zone. A and AAAA hold addresses; CNAME, MX and NS hold names, which you resolve in a second step; TXT holds text; and SOA holds the settings of the zone.

## Common pitfalls

> [!WARNING]
> - MX, NS and CNAME records hold names, never IP addresses. Look up the A record of that name to find the address.
> - Ask for the MX, TXT, NS and SOA records of the domain (`starfleet.lab`), not of a host inside it.
> - The trailing dot in `bridge.starfleet.lab.` is part of the fully qualified name. It does not change the name.
