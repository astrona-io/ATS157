# Repair The Name Lookup Of A Host — Solution

You solve this lab with `getent`, `dig`, `resolvectl` and `nano`. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check passes as you finish its task.

The addresses of `scout` and `relay` in the lab DNS server are different in every attempt. This walkthrough shows `192.168.157.145` and `192.168.157.210`; your VM prints its own values.

## Step 1: look at the starting state

Move into the work folder, then search `/etc/hosts` for the zone:

```sh
cd ~/resolver-157-010-03-01
grep -n starfleet /etc/hosts
```

```text
3:192.168.157.99  relay.starfleet.lab
```

The line number can differ on your VM. Compare the system lookup of `scout` with the lab DNS server:

```sh
getent hosts scout.starfleet.lab
```

The command prints nothing: the host cannot resolve `scout`.

```sh
dig +short @10.53.0.53 scout.starfleet.lab
```

```text
192.168.157.145
```

DNS has the record, so the fault is on the host. Print the DNS server that the resolver uses:

```sh
resolvectl dns | head -n 1
```

```text
Global: 10.53.0.1
```

The resolver asks `10.53.0.1`, the root server of the lab, which does no recursive lookups.

## Step 2: add console to /etc/hosts (check `hosts-entry`)

Open the file with `sudo nano /etc/hosts` and add this line at the end:

```text
192.168.157.40  console.starfleet.lab  console
```

Save with Ctrl+O and Enter, and leave `nano` with Ctrl+X. Check the lookup:

```sh
getent ahostsv4 console.starfleet.lab
```

```text
192.168.157.40  STREAM console.starfleet.lab
192.168.157.40  DGRAM  
192.168.157.40  RAW    
```

## Step 3: fix the resolver (check `resolver`)

The global DNS server comes from a drop-in file. Open it with `sudo nano /etc/systemd/resolved.conf.d/lab-dns.conf` and change the `DNS=` line so the file reads:

```text
[Resolve]
DNS=10.53.0.53
Domains=~lab
```

Save the file, then restart the resolver, which reads its settings only when it starts:

```sh
sudo systemctl restart systemd-resolved
```

Check the DNS server and the lookup:

```sh
resolvectl dns | head -n 1
```

```text
Global: 10.53.0.53
```

```sh
getent ahostsv4 scout.starfleet.lab
```

```text
192.168.157.145 STREAM scout.starfleet.lab
192.168.157.145 DGRAM  
192.168.157.145 RAW    
```

## Step 4: remove the old relay line (check `stale-entry`)

Open the file again with `sudo nano /etc/hosts` and delete the line `192.168.157.99  relay.starfleet.lab`. In `nano`, move to the line and press Ctrl+K to cut it. Save and leave `nano`. Check that the line is gone:

```sh
grep -c relay.starfleet.lab /etc/hosts
```

```text
0
```

`getent ahostsv4 relay.starfleet.lab` now prints the address from the lab DNS server, `192.168.157.210` in this walkthrough.

## Step 5: submit

When `astrona submit --watch` shows every check passing, stop it with Ctrl+C and run `astrona submit`. This grades the lab for real, ends the attempt and removes the lab.

To undo the console entry later, delete its line from `/etc/hosts` with `sudo nano /etc/hosts`.

## Common pitfalls

> [!WARNING]
> - A changed drop-in file does nothing until you restart `systemd-resolved`.
> - Do not edit `/etc/resolv.conf`. It points to the stub `127.0.0.53` and is not where the wrong server is set.
> - Adding `scout` to `/etc/hosts` hides the fault instead of fixing it, and the `resolver` check fails.
