---
title: Why Each Step Works
order: 1
summary: What each dig query of the solution asks, and what the checks compare.
---

# Why Each Step Works

This page explains what each query of the solution asks and what each check compares. Read it after you finished the lab, or when a check stays red and you want to know why.

## Asking the lab DNS server directly

Every query in the solution uses `@10.53.0.53`, so `dig` asks the lab DNS server itself and not the local resolver. The lab DNS server holds the zone `starfleet.lab`, so its answers are authoritative and never come from a cache. The checks ask the same server the same questions with `dig +short` and compare the answers with your lines.

## A and AAAA records

`dig` asks for an A record by default, so `dig +short @10.53.0.53 probe.starfleet.lab` prints the IPv4 address. The AAAA record holds the IPv6 address. IPv6 addresses can be written in several ways, for example with upper or lower case letters or with or without the `::` short form. The `aaaa-record` check compares the address itself, so any correct way of writing it passes.

## The CNAME record

A CNAME record says that one name is an alias for another. When you ask for the A record of an alias, the server answers with the CNAME record and then adds the records of the target. The first line of the answer is the CNAME record, and its last field is the target. The `cname-target` check compares names without regard to upper or lower case, and with or without the dot at the end.

## The MX record

An MX record belongs to a domain and names the server that takes its mail. It has two fields: the preference number and the name of the server. The `mx-host` check takes only the name from the lab DNS server and compares it with your `mx=` line in the same way as the CNAME check.

## Why the values change

The lab writes new records into the zone in every attempt. Answers copied from another attempt or from this walkthrough fail, because the checks ask the lab DNS server on your VM.
