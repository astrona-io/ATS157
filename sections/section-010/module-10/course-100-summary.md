# Summary

Hosts send packets to IP addresses, but people use names. Name resolution turns a name into an address. A program asks the stub resolver on its own host; on Ubuntu, the stub resolver reads `/etc/hosts` and then sends a DNS query to the local service `systemd-resolved` on `127.0.0.53`. `getent hosts <name>` asks the way a program does; `dig <name>` sends a DNS query and shows the answer.

DNS stores names in a tree. The root sits at the top and is written as a single dot. Below it are the top-level domains, then the domains that people register, then the hosts. A domain name is read from right to left, and a fully qualified name ends with a dot. A zone is the part of the tree that one administrator manages. Its authoritative servers hold its records and are named in NS records. A parent zone delegates each child zone with NS records that point to the child's servers.

A recursive resolver finds an answer for a client. It starts at a root server and follows referrals down the tree until an authoritative server gives the record. Every record has a TTL, the number of seconds a resolver may cache it. A cached answer shows a TTL that counts down; the authoritative server always shows the full TTL.

Key facts to remember:

- DNS servers answer on port 53, usually over UDP.
- A record: IPv4 address. AAAA record: IPv6 address. NS record: the name server of a zone.
- Recursive query: "find the answer for me". Iterative query: "tell me what you know".
- Referral: an answer with no record, only the NS records of the zone that knows more.

<!-- astrona:playground:destroy -->
