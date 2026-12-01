# Summary

`dig` sends one DNS query and prints the whole answer. `dig <name>` asks the local resolver; `dig @<server> <name>` asks one server directly. The header shows the status: `NOERROR` when the name exists, `NXDOMAIN` when it does not. `NOERROR` with no answer means the name exists but has no record of the type you asked for. The flags show whether the answer is authoritative (`aa`) and whether the server does recursive lookups (`ra`). The answer section holds the records, the authority section names the servers of the zone, and the footer names the server that answered.

Each record has a name, a TTL, the class `IN`, a type and its data. `dig` asks for an A record unless you put another type after the name, and `+short` or `+noall +answer` print only the answer.

Key facts to remember:

- A: IPv4 address. AAAA: IPv6 address.
- CNAME: the name is an alias for another name; the server follows it and adds the records of the target.
- MX: the mail server of a domain, with a preference number; the lowest number is tried first.
- TXT: free text, for example an SPF record.
- NS: the authoritative servers of a zone. SOA: the settings of a zone, with its serial number and timers.
- CNAME, MX and NS records hold names, so you look up their address in a second step.

<!-- astrona:playground:destroy -->
