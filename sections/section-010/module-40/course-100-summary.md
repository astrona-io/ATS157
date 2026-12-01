# Summary

A resolver finds an answer by walking down the DNS tree. It asks a root server, which answers with a referral: the NS records of the next zone, with no answer and without the `aa` flag. Each referral is a delegation from a parent zone to the servers of a child zone. When a name server lives inside the zone it serves, the parent also gives its address in a glue record, in the additional section. The walk ends at an authoritative server, which answers with the `aa` flag.

You can do the walk by hand with `dig +norecurse @<server> <name>`, one server at a time. `dig +trace` does it in one command: it asks for the root servers, follows each referral and prints one block per step. Each block ends with a `Received ... from` line that names the server of the records above it.

Key facts to remember:

- Referral: `NOERROR`, an empty answer section, NS records in the authority section, glue in the additional section.
- Authoritative answer: the `aa` flag and the records in the answer section.
- A name that does not exist ends the trace with the SOA record of its zone.
- `dig +trace` skips the cache of the local resolver. On the playground, start it with `@10.53.0.53`.

<!-- astrona:playground:destroy -->
