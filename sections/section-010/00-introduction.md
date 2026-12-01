# Name Resolution And DNS

People remember names such as `bridge.starfleet.lab`, but the network moves packets between IP addresses. Before a program can open a connection, the host must turn the name into an address. This step is called name resolution, and when it fails, nothing else works: the error says the host is unknown, even though the network is fine.

This section explains how name resolution works on a Linux host and on the internet. It starts with DNS, the Domain Name System: the system that stores names and their addresses on many servers and answers questions about them. You learn how the DNS hierarchy splits the work between the root servers, the servers of each top-level domain and the servers of each zone, and how a resolver finds an answer and keeps it for a while.

Next, you read DNS answers with `dig`. You meet the record types you see every day: A and AAAA records for addresses, CNAME records for aliases, MX records for mail, TXT records for free text, and NS and SOA records that describe a zone.

Then you look at your own host. Linux checks the file `/etc/hosts` before it asks DNS, and on Ubuntu the local resolver `systemd-resolved` decides which DNS server gets each question. You add a name by hand, and you find and fix a resolver that sends questions to the wrong server.

Last, you follow one lookup from the root of the hierarchy down to the server that holds the answer, with `dig +trace`. All of this runs against a small DNS hierarchy inside your practice machine, so you never depend on the internet.

## What you will learn

When you finish this section, you will be able to:

- Explain why hosts need names, and what DNS, a domain name and a resolver are.
- Describe the DNS hierarchy and how a recursive resolver finds and caches an answer.
- Query a DNS server with `dig` and read the header, the flags and every section of the answer.
- Read A, AAAA, CNAME, MX, TXT, NS and SOA records.
- Add a name to `/etc/hosts` and explain the order in which Linux looks up a name.
- Read and fix the configuration of `systemd-resolved` with `resolvectl`.
- Follow a lookup through the hierarchy with `dig +trace`, and explain delegation and glue records.
