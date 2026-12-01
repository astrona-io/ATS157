# Summary

A Linux host looks up a name in the order of the `hosts` line in `/etc/nsswitch.conf`, usually `files dns`. It reads `/etc/hosts` first, and asks DNS only when the file does not have the name. `/etc/hosts` holds one IP address and its names per line. A name you add there works at once, but only on that host. An old line in the file overrides DNS until you remove it.

`getent hosts <name>` looks up a name the way every program does. `dig @<server> <name>` asks one DNS server and never reads `/etc/hosts`. When the two disagree, the cause is on the host: a line in `/etc/hosts`, or the resolver settings.

On Ubuntu, `/etc/resolv.conf` is a symbolic link that names the stub `127.0.0.53` of `systemd-resolved`. The service picks the real DNS server from `/etc/systemd/resolved.conf`, its drop-in files in `/etc/systemd/resolved.conf.d/`, and the servers each network card got from DHCP. A routing domain such as `~lab` sends matching names to the servers that list it.

Key facts to remember:

- `resolvectl status`, `resolvectl dns` and `resolvectl domain` show the settings; `resolvectl query <name>` looks up a name and says where the answer came from.
- After a change to a drop-in file, run `sudo systemctl restart systemd-resolved`.
- `sudo resolvectl flush-caches` empties the cache.
- Do not edit `/etc/resolv.conf` on Ubuntu, and never remove `127.0.0.1 localhost` from `/etc/hosts`.

<!-- astrona:playground:destroy -->
