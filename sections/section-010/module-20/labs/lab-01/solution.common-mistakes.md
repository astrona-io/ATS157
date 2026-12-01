---
title: Common Mistakes
order: 2
summary: The mistakes that keep a check red in this lab, and how to fix each one.
---

# Common Mistakes

Each mistake below keeps one check red. The fix is always one or two commands.

## The mx= line has the number

`dig +short @10.53.0.53 starfleet.lab MX` prints `10 harbor.starfleet.lab.`. The `10` is the preference number, not part of the name. Write only the name, such as `mx=harbor.starfleet.lab`.

## The MX answer is empty

You asked for the MX record of a host, such as `probe.starfleet.lab`. The full answer then shows `status: NOERROR` with `ANSWER: 0`: the name exists, but it has no MX record. Ask for the MX record of the domain:

```sh
dig +short @10.53.0.53 starfleet.lab MX
```

## The cname= line has the address

`dig +short @10.53.0.53 console.starfleet.lab` prints two lines: the target name and then its address. The task asks for the name, which is the first line. Ask for the CNAME record alone to see only the name:

```sh
dig +short @10.53.0.53 console.starfleet.lab CNAME
```

## The aaaa= line has the IPv4 address

Without a type, `dig` asks for an A record. Put `AAAA` after the name to get the IPv6 address.

## A line has the wrong form

Each line needs the key, an equals sign and the value, such as `a=192.168.157.164`, with no quotes. Lines in another form are ignored. Print the file with `cat answers.txt` and fix it with `nano answers.txt`.
