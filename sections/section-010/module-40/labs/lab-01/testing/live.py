# The lab's own checks. check.py runs this file with wants(), answers(),
# command(), exists() and read() defined. The expected addresses come from
# the lab DNS server, which holds the zones of this attempt.
REPORT = WORKSPACE + '/report.txt'


def report(key):
    assert exists(REPORT), 'Missing ' + REPORT
    value = answers(REPORT).get(key)
    assert value, 'report.txt has no ' + key + '= line'
    return value


def lab_dns(name):
    result = command(['dig', '+short', '+time=2', '+tries=2', '@10.53.0.53', name, 'A'])
    lines = result.stdout.split()
    assert lines, 'The lab DNS server has no record for ' + name + '; end the lab and start it again'
    return lines[-1]


if wants('lab-server'):
    assert report('lab') == lab_dns('ns1.nic.lab'), 'lab= is not the address of the name server of lab.'

if wants('starfleet-server'):
    assert report('starfleet') == lab_dns('ns1.starfleet.lab'), \
        'starfleet= is not the address of the name server of starfleet.lab.'

if wants('answer'):
    assert report('beacon') == lab_dns('beacon.starfleet.lab'), \
        'beacon= is not the IPv4 address of beacon.starfleet.lab'
