# The lab's own checks. check.py runs this file with wants(), answers(),
# command(), exists() and read() defined. The expected values come from the
# lab DNS server, which holds the records of this attempt.
import ipaddress

ANSWERS = WORKSPACE + '/answers.txt'


def answer(key):
    assert exists(ANSWERS), 'Missing ' + ANSWERS
    value = answers(ANSWERS).get(key)
    assert value, 'answers.txt has no ' + key + '= line'
    return value


def lab_dns(name, record_type):
    """The records of one name and type on the lab DNS server, one per line."""
    result = command(['dig', '+short', '+time=2', '+tries=2', '@10.53.0.53', name, record_type])
    lines = result.stdout.splitlines()
    assert lines, 'The lab DNS server has no ' + record_type + ' record for ' + name + '; end the lab and start it again'
    return lines


def host_name(value):
    return value.strip().lower().rstrip('.')


if wants('a-record'):
    given = answer('a')
    assert given == lab_dns('probe.starfleet.lab', 'A')[0], 'a= is not the IPv4 address of probe.starfleet.lab'

if wants('aaaa-record'):
    given = answer('aaaa')
    expected = ipaddress.IPv6Address(lab_dns('probe.starfleet.lab', 'AAAA')[0])
    try:
        matches = ipaddress.IPv6Address(given) == expected
    except ValueError:
        matches = False
    assert matches, 'aaaa= is not the IPv6 address of probe.starfleet.lab'

if wants('cname-target'):
    given = host_name(answer('cname'))
    expected = host_name(lab_dns('console.starfleet.lab', 'CNAME')[0])
    assert given == expected, 'cname= is not the name that console.starfleet.lab is an alias for'

if wants('mx-host'):
    given = host_name(answer('mx'))
    expected = host_name(lab_dns('starfleet.lab', 'MX')[0].split()[-1])
    assert given == expected, 'mx= is not the name of the mail server of starfleet.lab'
