# How DNS Works

Every time you type a name into a browser, run `curl` against a host name or pull a container image, your host first asks: which IP address belongs to this name? The answer comes from DNS. When DNS fails, the error looks like a network failure, so you need to know how DNS works before you can tell the two apart.

This module explains the ideas behind DNS before you look at any records in detail. You meet names and the resolver that turns them into addresses, the hierarchy of servers that stores the names of the whole internet, and the steps of one lookup, including the cache that makes the next lookup fast.

## What you will learn

After this module, you can:

- explain why hosts need names, and what DNS, a fully qualified domain name and a resolver are;
- turn a name into an address with `getent hosts` and `dig +short`;
- describe the DNS hierarchy: the root, top-level domains, zones and authoritative servers;
- describe how a recursive resolver finds an answer, and what a TTL and the cache do.

## How the module is laid out

You start with **Names And Addresses**, which turns your first names into addresses and defines the words of DNS. **The DNS Hierarchy** shows how the names of the internet are split into zones and who answers for each zone. **A Lookup Step By Step** follows one question from a program to the server that holds the answer, and shows the cache at work.

This module has no graded lab. A knowledge check at the end tests the ideas.

## Before you start

You need a terminal and the Linux basics: `cd`, `cat` and `nano`. You should know that an IP address names one interface on a network, and that hosts send packets to IP addresses, not to names. The commands on these pages only ask questions; they change nothing.

## Your playground

Your playground is a small Ubuntu 24.04 virtual machine with `dig` installed. It also runs a small lab DNS hierarchy: a lab DNS server (CoreDNS) that answers for the domain `starfleet.lab` and its parents `lab.` and the root. The host is set up to send every name that ends in `.lab` to it, so you can follow every lookup without the internet.

Start your playground now and keep it running while you read:

<!-- astrona:playground -->
