# Trace A Lookup Through The Hierarchy — Solution

You solve this lab with `dig +trace` and a text editor. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check passes as you finish its task.

The addresses of the name servers and of `beacon` are different in every attempt. This walkthrough shows `10.53.0.240`, `10.53.0.158` and `192.168.157.119`; use the values your VM prints.

## Step 1: look at the starting state

Move into the work folder and list it:

```sh
cd ~/trace-157-010-04-01
ls -A
```

The folder is empty, so `ls -A` prints nothing. You create `report.txt` in the last step.

## Step 2: trace the lookup

Start the trace at the lab DNS server, which knows the lab root:

```sh
dig +trace @10.53.0.53 beacon.starfleet.lab
```

```text
; <<>> DiG 9.18.39-0ubuntu0.24.04.9-Ubuntu <<>> +trace @10.53.0.53 beacon.starfleet.lab
; (1 server found)
;; global options: +cmd
.			3600	IN	NS	a.root-servers.lab.
;; Received 93 bytes from 10.53.0.53#53(10.53.0.53) in 0 ms

lab.			3600	IN	NS	ns1.nic.lab.
;; Received 104 bytes from 10.53.0.23#53(a.root-servers.lab) in 0 ms

starfleet.lab.		3600	IN	NS	ns1.starfleet.lab.
;; Received 126 bytes from 10.53.0.240#53(ns1.nic.lab) in 0 ms

beacon.starfleet.lab.	300	IN	A	192.168.157.119
starfleet.lab.		300	IN	NS	ns1.starfleet.lab.
;; Received 129 bytes from 10.53.0.158#53(ns1.starfleet.lab) in 1 ms
```

Each block ends with the server that sent it. The root server referred the lookup to `ns1.nic.lab`, the server of `lab.`.

## Step 3: find the server of lab. (check `lab-server`)

The block that `ns1.nic.lab` sent ends with `Received 126 bytes from 10.53.0.240#53(ns1.nic.lab)`. The address of the server of `lab.` is `10.53.0.240`.

## Step 4: find the server of starfleet.lab. (check `starfleet-server`)

The last block came from `10.53.0.158#53(ns1.starfleet.lab)`. The address of the server of `starfleet.lab.` is `10.53.0.158`.

## Step 5: read the answer (check `answer`)

The last block holds the A record: `beacon.starfleet.lab` has the address `192.168.157.119`.

## Step 6: write the report

Open the file in `nano` with `nano report.txt` and add these lines, with your own values:

```text
lab=10.53.0.240
starfleet=10.53.0.158
beacon=192.168.157.119
```

Save with Ctrl+O and Enter, and leave `nano` with Ctrl+X. Print the file with `cat report.txt` to check it.

## Step 7: submit

When `astrona submit --watch` shows every check passing, stop it with Ctrl+C and run `astrona submit`. This grades the lab for real, ends the attempt and removes the lab.

The lab changed only `report.txt`. To undo it, remove the file with `rm report.txt`.

## Common pitfalls

> [!WARNING]
> - The records in a block come from the server in the `Received` line below them. The `lab.` NS record came from the root server, not from the server of `lab.`.
> - Without `@10.53.0.53`, the trace starts at the internet root servers and fails.
> - `10.53.0.53` is the lab DNS server, not the server of any one zone. Do not write it on any line.
