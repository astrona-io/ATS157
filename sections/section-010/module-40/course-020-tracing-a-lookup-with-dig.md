# Tracing A Lookup With dig

Walking the hierarchy by hand takes one query per level and careful reading of each referral. `dig +trace` does the walk for you: it starts at the root and follows each referral, and prints one block per step. This page traces names in the lab hierarchy and shows how to read each block.

## Trace a name

`dig +trace` first asks a DNS server for the list of root servers, and then asks each server itself. On your playground, always give `@10.53.0.53`, so that the first question goes to the lab DNS server, which knows the lab root:

```sh
dig +trace @10.53.0.53 relay.starfleet.lab
```

```text

; <<>> DiG 9.18.39-0ubuntu0.24.04.9-Ubuntu <<>> +trace @10.53.0.53 relay.starfleet.lab
; (1 server found)
;; global options: +cmd
.			3600	IN	NS	a.root-servers.lab.
;; Received 93 bytes from 10.53.0.53#53(10.53.0.53) in 0 ms

lab.			3600	IN	NS	ns1.nic.lab.
;; Received 103 bytes from 10.53.0.1#53(a.root-servers.lab) in 0 ms

starfleet.lab.		3600	IN	NS	ns1.starfleet.lab.
;; Received 125 bytes from 10.53.0.2#53(ns1.nic.lab) in 0 ms

relay.starfleet.lab.	300	IN	A	192.168.157.30
starfleet.lab.		300	IN	NS	ns1.starfleet.lab.
;; Received 127 bytes from 10.53.0.3#53(ns1.starfleet.lab) in 0 ms
```

The times are different on your playground.

## Read the blocks

Each block ends with a `;; Received ... from` line, which names the server that sent the records above it: its address, then its name in brackets. Read the trace from top to bottom:

1. The lab DNS server `10.53.0.53` gave the root name server, `a.root-servers.lab`.
2. The root server `10.53.0.1` gave a referral: `lab.` is served by `ns1.nic.lab`.
3. `ns1.nic.lab` on `10.53.0.2` gave a referral: `starfleet.lab.` is served by `ns1.starfleet.lab`.
4. `ns1.starfleet.lab` on `10.53.0.3` gave the answer: the A record `192.168.157.30`.

![Diagram: the four steps of dig +trace: the lab DNS server gives the root name server; the root server refers to ns1.nic.lab; ns1.nic.lab refers to ns1.starfleet.lab; ns1.starfleet.lab answers with the A record of relay](images/trace-steps.svg)

`dig +trace` prints only the NS records of each referral, not the glue. The address in the `Received` line shows which address it used for the next server.

## Where a lookup ends

A trace shows at which step a lookup stops. Trace a name that does not exist:

```sh
dig +trace @10.53.0.53 ghost.starfleet.lab
```

The first three blocks are the same as before. The last block is shortened here:

```text
starfleet.lab.		300	IN	SOA	ns1.starfleet.lab. hostmaster.starfleet.lab. 2026120101 7200 3600 1209600 300
;; Received 138 bytes from 10.53.0.3#53(ns1.starfleet.lab) in 0 ms
```

The authoritative server answered with only the SOA record of its zone: the name does not exist there. The delegation worked, so the fault, if there is one, is in the zone itself.

A trace also shows aliases. The last block for `www.starfleet.lab` holds the CNAME record and the A record of its target:

```text
www.starfleet.lab.	300	IN	CNAME	bridge.starfleet.lab.
bridge.starfleet.lab.	300	IN	A	192.168.157.10
starfleet.lab.		300	IN	NS	ns1.starfleet.lab.
;; Received 177 bytes from 10.53.0.3#53(ns1.starfleet.lab) in 0 ms
```

## Tracing on the internet

On a host with internet access, `dig +trace www.example.com` without `@` starts at the real root servers and walks down through `com.` to the servers of the domain. On your playground, that command would ask the real root servers for a `.lab` name, which they do not know. That is why every trace here starts with `@10.53.0.53`.

> [!TIP]
> **Why this matters for Cloud Native:** when a new domain for a cluster ingress does not resolve, `dig +trace` shows whether the registry delegates the domain to the cloud DNS zone you configured, or to old name servers.

You now know how to trace a lookup with `dig +trace`, how to read the server behind each block, and how to find the step where a lookup ends.

## Common pitfalls

> [!WARNING]
> - The records in a block come from the server named in the `Received` line below them, not above them.
> - `dig +trace` asks each server itself and skips the cache of your resolver. Its answer can differ from `dig <name>` while an old answer is still cached.
> - On the playground, a trace without `@10.53.0.53` starts at the internet root servers and fails for `.lab` names.
