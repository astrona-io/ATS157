# Follow A Lookup Through The Hierarchy

A recursive resolver hides a lot of work behind one answer. When a lookup fails or gives a wrong answer, you need to know which server in the chain is at fault: the parent zone that points to the wrong server, or the server that holds the wrong record. You find out by asking each server in turn, the way a resolver does.

This module walks down the DNS hierarchy by hand and then with `dig +trace`.

## What you will learn

After this module, you can:

- explain delegation and glue records, and read a referral;
- ask each server of the hierarchy in turn with `dig @<server>` and `+norecurse`;
- follow a lookup from the root to the authoritative server with `dig +trace`;
- name the server that gave each step of a trace, and find where a lookup ends.

## How the module is laid out

**Delegation And Glue** asks the root server, the server of `lab.` and the server of `starfleet.lab.` one by one, and reads each referral. **Tracing A Lookup With dig** does the same walk with one command. A graded lab follows, where you trace a name and report the servers on the way.

## Before you start

You should know that DNS names form a tree of zones, that NS records name the servers of a zone, and how to read the header, flags and sections of a `dig` answer. The commands on these pages only ask questions; they change nothing.

## Your playground

Your playground is a small Ubuntu 24.04 virtual machine with `dig`. A lab DNS hierarchy runs on it: a root server on `10.53.0.1`, the server of `lab.` on `10.53.0.2`, the server of `starfleet.lab.` on `10.53.0.3`, and a lab DNS server on `10.53.0.53` that holds all three zones.

Start your playground now and keep it running while you read:

<!-- astrona:playground -->
