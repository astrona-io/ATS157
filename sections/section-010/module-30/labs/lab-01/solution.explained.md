---
title: Why Each Step Works
order: 1
summary: How the host looks up each name, and what the checks compare.
---

# Why Each Step Works

This page explains what each change does and what each check compares. Read it after you finished the lab, or when a check stays red and you want to know why.

## The lookup order

The `hosts` line of `/etc/nsswitch.conf` reads `files dns`. The host reads `/etc/hosts` first and asks DNS only when the file does not have the name. All three checks use `getent ahostsv4` or read `/etc/hosts`, so they see the host the same way as every program does.

## The console entry

`console.starfleet.lab` is not in DNS, so the only way to resolve it on this host is a line in `/etc/hosts`. The file is read on every lookup, so the line works at once. The `hosts-entry` check reads the lines of `/etc/hosts` for the name, checks that they all hold `192.168.157.40`, and then checks that `getent ahostsv4 console.starfleet.lab` returns that address.

## The resolver

`/etc/resolv.conf` sends every query to `systemd-resolved` on `127.0.0.53`. `systemd-resolved` sends names under `lab` to the server in the drop-in file `/etc/systemd/resolved.conf.d/lab-dns.conf`. In the starting state, that is `10.53.0.1`, the lab root server. A root server answers only with a referral to the servers of `lab.`, and `systemd-resolved` does not follow referrals: it expects a server that does recursive lookups. So every `.lab` lookup fails. `10.53.0.53` answers for the whole zone. After the restart, `systemd-resolved` reads the drop-in file again and asks the right server.

The `resolver` check asks the lab DNS server for the address of `scout` and compares it with `getent ahostsv4 scout.starfleet.lab`. It fails when `/etc/hosts` has a line for `scout`, because such a line would hide the broken resolver instead of fixing it.

## The old relay entry

The line `192.168.157.99  relay.starfleet.lab` wins over DNS, because `files` comes before `dns`. Removing it lets the lookup reach DNS. The `stale-entry` check reads `/etc/hosts`, fails while any line still names `relay.starfleet.lab`, and also checks that the `127.0.0.1 localhost` line is still there.
