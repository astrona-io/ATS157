---
title: Common Mistakes
order: 2
summary: The mistakes that keep a check red in this lab, and how to fix each one.
---

# Common Mistakes

Each mistake below keeps one check red. The fix is always one or two commands.

## The trace fails at the start

You ran `dig +trace beacon.starfleet.lab` without `@10.53.0.53`. `dig` then starts at the root servers of the internet, which do not know `.lab`. Run the trace with the lab DNS server:

```sh
dig +trace @10.53.0.53 beacon.starfleet.lab
```

## The lab= line has the root server

The block with `lab. NS ns1.nic.lab.` ends with a line from `a.root-servers.lab`. That block shows the root server's referral. The server of `lab.` is the one in the next `Received` line, `(ns1.nic.lab)`.

## A line holds 10.53.0.53

`10.53.0.53` sent only the first block, the list of root servers. It is the lab DNS server, not the server of `lab.` or `starfleet.lab.`.

## The beacon= line has the name server address

The last block has two records: the A record of `beacon` and the NS record of the zone. The address you need is on the `beacon.starfleet.lab.` line.

## A line has the wrong form

Each line needs the key, an equals sign and the value, such as `lab=10.53.0.240`, with no quotes and no `#53`. Lines in another form are ignored. Print the file with `cat report.txt` and fix it with `nano report.txt`.
