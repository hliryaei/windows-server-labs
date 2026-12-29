# Troubleshooting — TP1

## 1. Unwanted NAT address in AD DNS

**Symptom:** an A-record lookup of AD1 returned both the expected internal IP (192.168.17.65) and its NAT IP (10.0.2.15). The latter was not suitable for domain communication over the internal network.

**Investigation:** queried the authoritative DNS server directly and compared the answers with the virtual adapter setup.

**Resolution:** disabled dynamic address registration on the external NAT adapter, restricted DNS listening to the internal interface and removed the unwanted A record. These changes were applied only to the lab VM.

**Verification:** queried AD1 and AD2 explicitly via DNS rather than relying on local name resolution; the intended internal A records, PTR records and LDAP SRV discovery records were confirmed.

**Lesson:** a multi-homed domain controller can register an unsuitable interface address. Successful ping or a local name lookup is not sufficient to establish correct domain DNS discovery.

## 2. Intermittent Active Directory replication

**Symptom:** `repadmin` reported errors 1908 (domain controller could not be found) and 8341 (directory service error) during testing.

**Investigation:** checked AD DNS records, reachability of relevant services, replication metadata and local time status. AD1 had a clock offset of several hours and reported its local CMOS clock as the time source.

**Resolution:** corrected time synchronization on AD1 and confirmed the expected DNS resolution. Rechecked directory replication.

**Verification:** `repadmin /showrepl` recorded successful attempts for the domain, configuration, schema, DomainDnsZones and ForestDnsZones naming contexts. The [captured summary](evidence/replication-summary.png) showed 0/5 failures for both DCs in both directions. The maximum delta was still about 3 h 49 min in one direction; longer observation would be necessary to establish healthy ongoing replication.

**Lesson:** directory service health depends on DNS, time and authentication as well as transport reachability. Verify each layer individually, then retest the actual failing operation.
