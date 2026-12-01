# Delegation And Glue

A resolver that starts at the root knows only the root servers. Each server it asks either answers or points it one level down. To see why a lookup goes wrong, you must read these pointers yourself. This page asks the three servers of the lab hierarchy, one after the other, for `relay.starfleet.lab`.

## Ask the root server

The root server of the lab is `a.root-servers.lab` on `10.53.0.1`. The output below is shortened to the header and the sections:

```sh
dig @10.53.0.1 relay.starfleet.lab
```

```text
;; ->>HEADER<<- opcode: QUERY, status: NOERROR, id: 4183
;; flags: qr rd; QUERY: 1, ANSWER: 0, AUTHORITY: 1, ADDITIONAL: 2
;; WARNING: recursion requested but not available

;; AUTHORITY SECTION:
lab.			3600	IN	NS	ns1.nic.lab.

;; ADDITIONAL SECTION:
ns1.nic.lab.		3600	IN	A	10.53.0.2
```

The answer section is empty, and `aa` is missing from the flags. This is a referral: the root server does not know the name, but it knows who is responsible for `lab.`. The authority section holds the NS record of the delegation. The additional section gives the address of that name server.

## Glue records

The address `ns1.nic.lab A 10.53.0.2` in the additional section is a glue record: an address record that the parent zone keeps for a name server inside the child zone. Without it, there would be a loop. To find the address of `ns1.nic.lab`, a resolver would need to ask the server of `lab.`, which is `ns1.nic.lab` itself.

![Diagram: the zone lab. on ns1.nic.lab holds the NS record that delegates starfleet.lab to ns1.starfleet.lab, and the glue A record with its address 10.53.0.3; the zone starfleet.lab on ns1.starfleet.lab holds the authoritative records such as relay](images/delegation-glue.svg)

A parent needs glue only when the name server lives inside the zone it serves. A domain whose name servers are in another domain, such as a zone in `.com` served by name servers in `.net`, needs no glue.

## Ask the server of lab.

Next, ask `ns1.nic.lab` on `10.53.0.2`. The option `+norecurse` clears the `rd` flag, so `dig` asks the way a resolver does: "tell me what you know". The output is shortened again:

```sh
dig +norecurse @10.53.0.2 relay.starfleet.lab
```

```text
;; ->>HEADER<<- opcode: QUERY, status: NOERROR, id: 48495
;; flags: qr; QUERY: 1, ANSWER: 0, AUTHORITY: 1, ADDITIONAL: 2

;; AUTHORITY SECTION:
starfleet.lab.		3600	IN	NS	ns1.starfleet.lab.

;; ADDITIONAL SECTION:
ns1.starfleet.lab.	3600	IN	A	10.53.0.3
```

Another referral, one level down: `starfleet.lab.` is delegated to `ns1.starfleet.lab`, and the glue record gives its address, `10.53.0.3`.

## Ask the authoritative server

Last, ask `ns1.starfleet.lab` on `10.53.0.3`:

```sh
dig +norecurse @10.53.0.3 relay.starfleet.lab
```

```text
;; ->>HEADER<<- opcode: QUERY, status: NOERROR, id: 47952
;; flags: qr aa; QUERY: 1, ANSWER: 1, AUTHORITY: 1, ADDITIONAL: 1

;; ANSWER SECTION:
relay.starfleet.lab.	300	IN	A	192.168.157.30

;; AUTHORITY SECTION:
starfleet.lab.		300	IN	NS	ns1.starfleet.lab.
```

Now the answer section holds the record, and the flags include `aa`: this server is authoritative for the zone. The walk is over. A recursive resolver does exactly these three steps, and then caches each referral and the answer for their TTL.

> [!TIP]
> **Why this matters for Cloud Native:** tools such as ExternalDNS create records for Kubernetes Services in a cloud DNS zone. If the parent zone delegates to the wrong name servers, the records exist but nobody finds them. Asking the parent with `dig +norecurse @<parent server>` shows where it points.

You now know how to read a referral, why glue records exist, and how to walk the hierarchy by hand with `dig @<server>` and `+norecurse` until a server answers with the `aa` flag.

## Common pitfalls

> [!WARNING]
> - A referral has status `NOERROR` but an empty answer section. Read the authority section to see where it points.
> - Glue records appear in the additional section, not in the answer. They are only hints for finding the next server.
> - Without `+norecurse`, `dig` asks for recursion. Servers that do no recursion answer the same, but a recursive resolver would return the final answer and hide the steps.
