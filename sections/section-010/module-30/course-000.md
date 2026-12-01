# Local Names And The Resolver

A name lookup on a Linux host does not start with DNS. The host first reads a local file, and then hands the question to a local resolver service that picks the DNS server. When a name resolves to the wrong address, or not at all, the fault is often on the host itself: an old line in a file, or a resolver that asks the wrong server.

This module shows where a Linux host looks for a name, in which order, and how to change and repair each step.

## What you will learn

After this module, you can:

- explain the order in which Linux looks up a name, from `/etc/nsswitch.conf`;
- add a name to `/etc/hosts`, and find and remove an entry that is out of date;
- tell `getent` from `dig`, and use each for the right question;
- read the settings of `systemd-resolved` with `resolvectl` and `/etc/resolv.conf`;
- change the DNS server of the resolver with a drop-in file, restart it and check the result.

## How the module is laid out

**The Hosts File** shows the lookup order and the file `/etc/hosts`, where you add, find and remove names by hand. **The System Resolver** looks at `systemd-resolved`: where it gets its DNS servers, how to read its settings, and how to fix them. A graded lab follows, where you repair the name lookup of a host.

## Before you start

You should know that DNS turns names into IP addresses, and that `dig @<server> <name>` asks one DNS server directly. You need `sudo`, `nano` and a few minutes. Every change on these pages comes with a way to undo it.

## Your playground

Your playground is a small Ubuntu 24.04 virtual machine. A lab DNS server (CoreDNS) answers on `10.53.0.53` for the zone `starfleet.lab`, and `systemd-resolved` sends every name that ends in `.lab` to it. You can change `/etc/hosts` and the resolver settings without risk; if something breaks, start the playground again.

Start your playground now and keep it running while you read:

<!-- astrona:playground -->
