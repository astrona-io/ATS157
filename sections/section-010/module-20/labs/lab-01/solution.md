# Read The Records Of A Zone — Solution

You solve this lab with `dig` and a text editor. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check passes as you finish its task.

The records of the zone are different in every attempt. This walkthrough shows the values `192.168.157.164`, `2001:db8:157::c9d`, `scout.starfleet.lab` and `harbor.starfleet.lab`; use the values your VM prints.

## Step 1: look at the starting state

Move into the work folder and list it:

```sh
cd ~/records-157-010-02-01
ls -A
```

The folder is empty, so `ls -A` prints nothing. You create `answers.txt` in the last step.

## Step 2: read the A record (check `a-record`)

Ask the lab DNS server for the A record of `probe.starfleet.lab`. `dig` asks for an A record when you give no type:

```sh
dig +short @10.53.0.53 probe.starfleet.lab
```

```text
192.168.157.164
```

## Step 3: read the AAAA record (check `aaaa-record`)

Put the type `AAAA` after the name:

```sh
dig +short @10.53.0.53 probe.starfleet.lab AAAA
```

```text
2001:db8:157::c9d
```

## Step 4: follow the alias (check `cname-target`)

Print the answer section for `console.starfleet.lab`:

```sh
dig +noall +answer @10.53.0.53 console.starfleet.lab
```

```text
console.starfleet.lab.	300	IN	CNAME	scout.starfleet.lab.
scout.starfleet.lab.	300	IN	A	192.168.157.20
```

The CNAME record says that `console` is an alias for `scout.starfleet.lab`. The A record below it belongs to `scout`, which the server added for you.

## Step 5: find the mail server (check `mx-host`)

The MX record belongs to the domain, so ask for the MX record of `starfleet.lab`:

```sh
dig +short @10.53.0.53 starfleet.lab MX
```

```text
10 harbor.starfleet.lab.
```

`10` is the preference number; the mail server is `harbor.starfleet.lab`.

## Step 6: write the answers

Open the file in `nano` with `nano answers.txt` and add these lines, with your own values:

```text
a=192.168.157.164
aaaa=2001:db8:157::c9d
cname=scout.starfleet.lab
mx=harbor.starfleet.lab
```

Save with Ctrl+O and Enter, and leave `nano` with Ctrl+X. Print the file with `cat answers.txt` to check it.

## Step 7: submit

When `astrona submit --watch` shows every check passing, stop it with Ctrl+C and run `astrona submit`. This grades the lab for real, ends the attempt and removes the lab.

The lab changed only `answers.txt`. To undo it, remove the file with `rm answers.txt`.

## Common pitfalls

> [!WARNING]
> - The MX answer has two fields. Write only the name after the number on the `mx=` line.
> - Ask for the MX record of `starfleet.lab`, not of a host. A host has no MX record, so the answer is empty.
> - Do not copy the values of this walkthrough. Your zone has its own records.
