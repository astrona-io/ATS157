# Repair The Name Lookup Of A Host

Since the last change on this host, the crew reports that `scout.starfleet.lab` does not resolve and that `relay.starfleet.lab` reaches an old address. The new host `console.starfleet.lab` at `192.168.157.40` is not in DNS yet. The lab DNS server `10.53.0.53` holds the correct records for the zone `starfleet.lab`.

1. Make `console.starfleet.lab` resolve to `192.168.157.40` on this host, with a line in `/etc/hosts`.
2. Fix the resolver settings, so that `scout.starfleet.lab` resolves to its address in the lab DNS server.
3. Remove the out-of-date entry for `relay.starfleet.lab`.

You are done when `astrona submit --watch` shows every check passing. Do not add a line for `scout` to `/etc/hosts`, and keep the `127.0.0.1 localhost` line.
