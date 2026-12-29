# Troubleshooting — TP2

## 1. Domain join failed on a cloned VM

**Symptom:** the new member server could not join the domain after cloning an existing Windows Server VM; the lab identified a SID-related issue.

**Resolution:** generalized the fresh lab clone with Sysprep, then reconfigured its hostname, static network and DNS settings and joined it to the domain. This was done on the disposable member-server clone, not on a deployed domain controller.

**Verification:** `Get-CimInstance Win32_ComputerSystem` reported `PartOfDomain=True`.

**Lesson:** prepare VM templates for unique identities before joining a domain; do not casually generalize an installed DC or an existing production member.

## 2. Error 1385 when launching Active Directory MMC

**Symptom:** launching MMC with the standard domain-user account on AD2 failed, because the required logon type was not granted.

**Resolution:** kept DC logon rights intact. For the limited comparison, used `runas /netonly` with the test account and selected AD1 as the target DC. The local process token remained that of the caller; only network credentials changed.

**Verification:** the standard-credential view did not show the new-user action for the Users container, whereas the administrative view did. This is a UI observation and not a comprehensive permissions test.

**Lesson:** logon rights and directory-object authorization are distinct. A dedicated domain-member management workstation and deliberately scoped authorization tests would provide stronger evidence.

## 3. Schema update blocked by FSMO and replication errors

**Symptom:** the first attempt at adding a custom schema attribute failed with 8610 (FSMO role ownership could not be verified). `repadmin /showrepl AD1` showed 8524 DNS lookup failures on the configuration and schema naming contexts.

**Investigation:** identified AD1 as Schema Master; checked DNS host records and the replication partner's GUID CNAME record, then examined the failing partitions.

**Resolution:** after verifying name resolution, performed targeted replication from AD2 to AD1 for the configuration and schema naming contexts. Rechecked replication status before continuing with the schema operation.

**Verification:** the latest `repadmin /showrepl AD1` reported successful attempts on all five naming contexts. The custom attribute was subsequently created, associated with the user class and assigned to a lab user. [Independent queries to AD1 and AD2](evidence/application-attribute.png) returned the same attribute value.

**Lesson:** reaching the Schema Master over the network is not enough; DNS discovery and directory replication must also be healthy. Schema modifications persist across the forest and require much stronger change and recovery controls in a real environment.

## Further reading

References from the original reports (Microsoft Learn):

- [AD replication error 8524: DNS lookup failure](https://learn.microsoft.com/fr-fr/troubleshoot/windows-server/active-directory/replication-error-8524)
- [Install and configure DHCP Server](https://learn.microsoft.com/fr-fr/windows-server/networking/technologies/dhcp/quickstart-install-configure-dhcp-server)
