# DNS Record Types

A DNS server stores more than addresses. It knows which name is an alias for another, which server takes the mail of a domain, which servers answer for a zone, and short pieces of text that other systems check. Each kind of fact is a record type. When something does not resolve as you expect, you read these records with `dig`.

This module teaches you to read a full `dig` answer and the record types you meet every day.

## What you will learn

After this module, you can:

- query a DNS server with `dig` and read its header, flags, status and sections;
- ask for a record type, and read A and AAAA records;
- tell a name that does not exist (NXDOMAIN) from a name that has no record of the type you asked for;
- read CNAME, MX, TXT, NS and SOA records, and follow an alias or a mail server to its address.

## How the module is laid out

**Reading dig Output** takes one full answer apart, line by line, and shows A and AAAA records and the status of a failed query. **CNAME, MX, TXT And NS Records** reads the other common record types of one zone. A graded lab follows, where you read the records of a zone and write down what you find.

## Before you start

You should know that DNS turns names into IP addresses, that names form a tree of zones, and that each zone has authoritative servers that hold its records. A record carries a TTL, the number of seconds a resolver may cache it. The commands on these pages only ask questions; they change nothing.

## Your playground

Your playground is a small Ubuntu 24.04 virtual machine with `dig` installed. A lab DNS server (CoreDNS) answers on `10.53.0.53` for the zone `starfleet.lab`, and the host sends every name that ends in `.lab` to it.

Start your playground now and keep it running while you read:

<!-- astrona:playground -->
