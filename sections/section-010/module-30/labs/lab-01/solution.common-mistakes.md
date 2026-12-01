---
title: Common Mistakes
order: 2
summary: The mistakes that keep a check red in this lab, and how to fix each one.
---

# Common Mistakes

Each mistake below keeps one check red. The fix is always one or two commands.

## nano cannot save /etc/hosts

You opened the file without `sudo`, and `nano` prints `[ Error writing /etc/hosts: Permission denied ]`. Leave `nano`, then open the file again with `sudo nano /etc/hosts`.

## scout still does not resolve

You changed the drop-in file but did not restart the resolver. `resolvectl dns | head -n 1` still prints `Global: 10.53.0.1`. Restart it:

```sh
sudo systemctl restart systemd-resolved
```

You may also have edited `/etc/resolv.conf`. That file only names the local stub `127.0.0.53`; the wrong server is set in `/etc/systemd/resolved.conf.d/lab-dns.conf`.

## The resolver check fails although scout resolves

You added a line for `scout` to `/etc/hosts`. That line hides the fault. Remove it with `sudo nano /etc/hosts` and fix the drop-in file instead.

## The stale-entry check fails after the edit

You removed too much: the `127.0.0.1 localhost` line is gone. Add it back at the top of `/etc/hosts`:

```text
127.0.0.1 localhost
```

## console resolves to another address

A typing mistake in the address or the name. Print the line with `grep -n console /etc/hosts` and fix it with `sudo nano /etc/hosts`.
