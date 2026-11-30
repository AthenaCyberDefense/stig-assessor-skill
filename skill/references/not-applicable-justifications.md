# Not Applicable justifications

Not Applicable is the status most often challenged in review, because it removes a rule from the
assessment entirely. Use it correctly and document it so it survives that review.

## When N/A is legitimate

Use `NotApplicable` only when **the rule itself says when it doesn't apply, and that condition is
true for this system.** Check Content usually spells it out, for example "If the system is not a
domain controller, this is Not Applicable" or "If no [product] is installed, this is NA."

You need two things:

1. **The condition:** quote the applicability sentence from the Check Content.
2. **The fact:** evidence that the system meets it (a command showing the role or feature isn't
   installed, an architecture document, an interview), confirmed by the user.

If the rule text gives no applicability condition, N/A is very rarely correct. Say so, and discuss
the alternatives below.

## When it is NOT N/A

| Situation | Correct handling |
|---|---|
| "We accept the risk" | **Open.** Risk acceptance is an AO decision recorded in the POA&M or risk register, not a status. |
| "It's mitigated by another control" | **Open**, mitigation documented in Finding Details; possibly a severity-override discussion. |
| "It's handled by the enclave / cloud provider" | Usually **Not a Finding** by inheritance, citing the providing control and its reference, unless the rule's own text makes it N/A. |
| "We'll fix it next quarter" | **Open**, with the remediation date in Comments. |
| "The tool doesn't check this" | Still **Not Reviewed** until someone verifies it manually. |
| "Nobody uses that feature" | Only N/A if the feature is *absent or disabled* and the rule says that makes it N/A. Unused but present is usually Open or Not a Finding on its merits. |

## Write-up template

```
Method: Applicability review per Check Content.
Applicability condition: "<quoted sentence from the Check Content>"
Evidence: <fact establishing the condition, quoted>
Result: Not Applicable - <condition> is met because <fact>.
Verified: <date> on <host>
```

## Batches of N/A

When one fact makes many rules N/A (for example a whole STIG section for a role the system doesn't
hold):

1. Confirm the fact once with the user and record its evidence.
2. Check *each* rule's own applicability sentence. Similar rules don't always share the same
   condition.
3. List the rules and the proposed write-up, and get approval before any bulk change (SKILL.md rule 5).
4. Each finding gets its own Finding Details quoting its own condition. Never use one generic
   "N/A per architecture" sentence for all of them.

## Standard architectural N/A patterns (RHEL 9)

The conditions below are quoted from the RHEL 9 STIG, Version 2, Release 10. Rule IDs and wording
change between releases, so always confirm the sentence in the user's own checklist with
`get_finding` before relying on it. The Finding Details templates are plain text; the fences around
them only mark where each template starts and ends.

### 1. Headless servers (graphical user interface rules)

**Rules:** the GNOME, display-manager and graphical session-lock rules, 23 rules in V2R10, for example
V-258021, V-258023 and V-258025.

**Condition:** "If the system does not have any graphical user interface installed, this
requirement is Not Applicable."

The condition is that no GUI is *installed*, not just that none is running, so the evidence must come
from the package database.

```
Method: Applicability review per Check Content.
Applicability condition: "If the system does not have any graphical user interface installed, this requirement is Not Applicable."
Evidence: System built from the Minimal Install profile. systemctl get-default returned multi-user.target. rpm -qa | grep -E 'xorg|gdm|gnome' returned no output.
Result: Not Applicable - no graphical user interface is installed.
Verified: <date> on <host>.example by <assessor>
```

### 2. Virtual machine guests

Being a VM does **not** by itself make hardware rules N/A. Only rules whose own text names the
virtual or hardware situation qualify.

**V-257879 (CAT I), data-at-rest encryption provided below the OS.**
Condition: "If there is a documented and approved reason for not having data-at-rest encryption at
the operating system level, such as encryption provided by a hypervisor or a disk storage array in a
virtualized environment, this requirement is Not Applicable."

The condition requires a *documented and approved reason*, not just the fact that the platform
encrypts. Cite the document that records the approval and the platform encryption that provides it
(for example the hypervisor's VM encryption or the cloud provider's volume encryption). As a CAT I,
this one draws scrutiny, so a vague reference will not survive review.

```
Method: Applicability review per Check Content; document review.
Applicability condition: "If there is a documented and approved reason for not having data-at-rest encryption at the operating system level, such as encryption provided by a hypervisor or a disk storage array in a virtualized environment, this requirement is Not Applicable."
Evidence: <document title, version/date, section> records the approved reason: data at rest for this VM is encrypted by <hypervisor or storage-array encryption, named>. sudo lsblk --tree shows no OS-level crypt devices, consistent with that design.
Result: Not Applicable - data-at-rest encryption is provided below the OS under a documented and approved design.
Verified: <date> on <host>.example by <assessor>
```

**V-258040, wireless network adapters.**
Condition: "This requirement is Not Applicable for systems that do not have physical wireless network
radios."

```
Method: Applicability review per Check Content.
Applicability condition: "This requirement is Not Applicable for systems that do not have physical wireless network radios."
Evidence: System is a virtual machine. nmcli device status lists only eth0 (ethernet) and lo (loopback); no wifi or wifi-p2p devices are present.
Result: Not Applicable - the system has no physical wireless network radios.
Verified: <date> on <host>.example by <assessor>
```

**V-258038, blocking unauthorized peripherals (USBGuard).**
Condition: "If the system is virtual machine with no virtual or physical USB peripherals attached,
this is Not Applicable."

Both halves matter: the system must be a VM *and* have no USB peripherals attached, virtual ones
included. Many hypervisors attach a virtual USB tablet or keyboard by default; if one is present, the
rule applies. Take the evidence from the hypervisor's VM configuration, and back it with what the
guest sees.

```
Method: Applicability review per Check Content.
Applicability condition: "If the system is virtual machine with no virtual or physical USB peripherals attached, this is Not Applicable."
Evidence: The system is a virtual machine. <hypervisor> VM configuration for <host> lists no USB controllers or USB devices. lsusb returned no devices.
Result: Not Applicable - virtual machine with no virtual or physical USB peripherals attached.
Verified: <date> on <host>.example by <assessor>
```

The same fact leads to a *different* status on the related USBGuard rules, and this is exactly why
each rule's own sentence must be read. V-258035 (USBGuard installed), V-258036 (USBGuard enabled) and
V-258037 (USBGuard audit logging) each say: "If the system is virtual machine with no virtual or
physical USB peripherals attached, this is not a finding." On such a VM, record those three as
**Not a Finding** with the same evidence, not as Not Applicable. V-258034 (USB mass storage) has no
VM condition at all; see the table at the end.

### 3. Dedicated roles and absent services

Many RHEL 9 rules apply only when a particular service is installed or configured, or say they are
N/A for one specific role. These suit dedicated servers well. Evidence is usually one `rpm -q` or
`findmnt` command, but each rule still gets its own Finding Details quoting its own condition.

| Rule | Condition (quoted) | Typical evidence |
|---|---|---|
| V-258242 (CAT I), bind encryption | "If the "bind" package is not installed, this requirement is Not Applicable." | rpm -q bind |
| V-258232 (CAT I), IPsec tunnels | "If the ipsec service is not installed, this requirement is Not Applicable." | rpm -q libreswan |
| V-257951, mail relaying | "If postfix is not installed, this is Not Applicable." | rpm -q postfix |
| V-257854, V-257855, V-257856, NFS mount options | "If no NFS mounts are configured, this requirement is Not Applicable." | findmnt -t nfs,nfs4 and /etc/fstab |
| V-257946, chrony acting as a server | "If the server is serving as an NTP server, this is not applicable." | The documented role of the system (for example the SSP) and the chrony configuration |

Note the direction of the last row: V-257946 is N/A only for a system whose *authorized role* is NTP
server. On every other system it applies.

### 4. Cloud and centrally managed environments

These match GovCloud and enterprise deployments, where a platform or central service does the job
the local setting would.

| Rule | Condition (quoted) | Typical evidence |
|---|---|---|
| V-257948, two DNS servers | "If the system is running in a cloud platform and the cloud provider gives a single, highly available IP address for DNS configuration, this control is Not Applicable." | /etc/resolv.conf showing the provider's resolver, plus the provider documentation |
| V-258077, terminate idle sessions | "For cloud-hosted systems where "ClientAliveInterval" (V-257996) is configured, this setting is not applicable." | Cloud-hosted, and the V-257996 result showing ClientAliveInterval configured |
| V-258056, lockout within 15 minutes | "If the system administrator demonstrates the use of an approved centralized account management method that locks an account after three unsuccessful logon attempts within a period of 15 minutes, this requirement is Not Applicable." | The central policy (for example the IdM or AD lockout policy) and its approval |

The last row is narrow: it covers only V-258056. Central identity infrastructure does not make the
other local account rules N/A. Their check text examines local files, so check them on their merits.

### Not N/A, even though it's tempting

| Rule | Why it's still assessed |
|---|---|
| V-258034, USB mass storage | No N/A condition. On a VM it's Not a Finding once usb-storage is blacklisted, or Open, unless the ISSO has documented USB storage as an operational requirement. |
| V-258039, Bluetooth | No N/A condition. Same handling as V-258034: blacklist the module or document the operational need with the ISSO. |
| V-258068, shell session timeout | No N/A condition. It covers every interactive shell, including administrators' SSH sessions on a headless server. See example 03. |

The STIGs assigned to a system are a separate question. If a product isn't on the system (a browser
on a database server, say), its STIG simply isn't part of the assessment; that is scoping, not a
rule-level N/A.
