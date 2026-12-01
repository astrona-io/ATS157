# The lab's own checks. check.py runs this file with wants(), command(),
# read() and exists() defined. The expected addresses come from the lab DNS
# server, which holds the records of this attempt.
HOSTS = '/etc/hosts'


def hosts_lines():
    """The lines of /etc/hosts without comments, as lists of fields."""
    lines = []
    for line in read(HOSTS).splitlines():
        fields = line.split('#', 1)[0].split()
        if fields:
            lines.append(fields)
    return lines


def lines_for(name):
    return [fields for fields in hosts_lines() if name in (n.lower() for n in fields[1:])]


def system_ipv4(name):
    """The IPv4 addresses of a name through the system resolver (getent)."""
    result = command(['getent', 'ahostsv4', name], success=False)
    assert result.returncode == 0, name + ' does not resolve on this host'
    return {line.split()[0] for line in result.stdout.splitlines() if line.strip()}


def lab_dns(name):
    result = command(['dig', '+short', '+time=2', '+tries=2', '@10.53.0.53', name, 'A'])
    lines = result.stdout.split()
    assert lines, 'The lab DNS server has no record for ' + name + '; end the lab and start it again'
    return lines[-1]


if wants('hosts-entry'):
    entries = lines_for('console.starfleet.lab')
    assert entries, '/etc/hosts has no line for console.starfleet.lab'
    assert all(fields[0] == '192.168.157.40' for fields in entries), \
        'console.starfleet.lab is not mapped to 192.168.157.40 in /etc/hosts'
    assert system_ipv4('console.starfleet.lab') == {'192.168.157.40'}, \
        'console.starfleet.lab does not resolve to 192.168.157.40'

if wants('resolver'):
    assert not lines_for('scout.starfleet.lab') and not lines_for('scout'), \
        '/etc/hosts has a line for scout; fix the resolver instead'
    expected = lab_dns('scout.starfleet.lab')
    assert system_ipv4('scout.starfleet.lab') == {expected}, \
        'scout.starfleet.lab does not resolve to its address in the lab DNS server'

if wants('stale-entry'):
    assert not lines_for('relay.starfleet.lab'), '/etc/hosts still has a line for relay.starfleet.lab'
    assert any(fields[0] == '127.0.0.1' and 'localhost' in fields[1:] for fields in hosts_lines()), \
        '/etc/hosts lost the 127.0.0.1 localhost line'
