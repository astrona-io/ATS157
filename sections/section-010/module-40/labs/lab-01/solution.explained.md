---
title: Why Each Step Works
order: 1
summary: How dig +trace walks the hierarchy, and what the checks compare.
---

# Why Each Step Works

This page explains how the trace finds each server and what each check compares. Read it after you finished the lab, or when a check stays red and you want to know why.

## How the trace walks the hierarchy

`dig +trace @10.53.0.53` first asks the lab DNS server for the NS records of the root, and gets `a.root-servers.lab`. It finds the address of that server and asks it for the name. The root server does not know the name, so it answers with a referral to the servers of `lab.`, with their address as a glue record. `dig` asks that server and gets the next referral, and so on, until an authoritative server answers.

## Reading the server of each block

Each block of the trace ends with a line `;; Received <size> bytes from <address>#53(<name>)`. The address is the server that `dig` asked in that step, and the records above the line are what it answered. So the block from `ns1.nic.lab` gives you the address of the server of `lab.`, and the last block, from `ns1.starfleet.lab`, gives you the address of the server of `starfleet.lab.` and the answer.

## What the checks compare

The checks ask the lab DNS server `10.53.0.53` for the A records of `ns1.nic.lab`, `ns1.starfleet.lab` and `beacon.starfleet.lab`, and compare them with your `lab=`, `starfleet=` and `beacon=` lines. These are the same addresses that the trace used, because the glue records in the parent zones hold them.

## Why the values change

The lab gives the root server, the server of `lab.`, the server of `starfleet.lab.` and `beacon` new addresses in every attempt. A report copied from another attempt or from this walkthrough fails, because the checks ask the hierarchy on your VM.
