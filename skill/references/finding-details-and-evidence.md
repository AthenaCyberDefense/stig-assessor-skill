# Finding Details and evidence

Finding Details is the official record of *how* a determination was made. A good one lets a reviewer
who has never seen the system agree with the status without asking a follow-up question.

## Structure

Use this shape, in plain text with no Markdown, since checklist viewers display text literally:

```
Method: <how it was verified - manual check per Check Content / SCAP / document review / interview>
Evidence: <what was observed, quoted where possible>
Required: <the condition from the Check Content>
Actual: <what the evidence shows>
Result: <Not a Finding | Open | Not Applicable> - <one-line reason>
Verified: <date> on <host> by <assessor, if the user provides it>
```

Drop lines that don't apply. Keep it short: quote only the relevant part of a long command output,
and note that it was trimmed.

## Rules for evidence

- **Quote, don't paraphrase,** for technical evidence: the exact value, key, line or setting.
- **Date and host every observation.** Evidence without them can't be re-verified. The date is when the
  evidence was collected: use the date the user gives; if they don't say, use today's date and tell
  them you did. Cite a SCAP scan date only if the user provided it (the note ckl-mcp adds shows when
  results were applied, not when the scan ran).
- **Name documents precisely:** title, version or date, and section. "Per policy" isn't evidence.
- **Interviews:** record the role (not necessarily the name, unless the user wants it), the date, and
  the substance of the answer.
- **No secrets.** If output contains passwords, keys, tokens or personal data, redact it before it
  goes into the record and tell the user you did.
- **Placeholders, not guesses.** When the user hasn't supplied something, write
  `[ASSESSOR TO CONFIRM: ...]` and point it out. Never fill it in yourself.

## By determination

**Not a Finding:** show that the actual state meets the requirement. If the rule has several
conditions, address each one.

**Open:** state what doesn't meet the requirement and the gap ("Actual: 60 days; Required: 60 days or
less" is not Open; check your comparison). Reference the Fix Text if useful. If a mitigation exists,
describe it factually. It doesn't change the status, but it informs the POA&M and any severity
discussion.

**Not Applicable:** see [Not Applicable justifications](not-applicable-justifications.md). The
Finding Details must quote the applicability condition and the fact that triggers it.

## Comments versus Finding Details versus Internal Notes

| Field | Audience | Use it for |
|---|---|---|
| Finding Details | Reviewers, AO, eMASS | The determination and its evidence (above) |
| Comments | Reviewers | Context: POA&M references, tickets, planned remediation dates |
| Internal Notes | The team only, never in `.ckl` / `.cklb` | Open questions, who to ask, reasoning drafts |

## Severity overrides

A severity override changes the CAT of a finding, usually down, because of a mitigating factor. It
requires a justification and, in most programs, AO approval. You can **draft** the justification
(`severityJustification`), but never set `severityOverride` unless the user tells you it's approved,
and never suggest an override just to make the numbers look better.

A defensible justification states the mitigation, how it reduces the likelihood or impact of *this*
weakness specifically, and the evidence that the mitigation is in place.

## Exemplary write-ups by determination

These are complete Finding Details as they should appear in the checklist: plain text only, with no
Markdown, backticks, bold or quote markers, because checklist viewers and eMASS display the text
literally. The fences around each one only mark where it starts and ends; they are not part of the
text. Rule text is from the RHEL 9 STIG, Version 2, Release 10. Hosts are fictional.

### Open: V-258107, minimum 15-character passwords (CAT II)

Note that the rule's command checks both the main file and the drop-in directory. A value in
`pwquality.conf.d` can override the main file, so evidence from the main file alone is incomplete.

```
Method: Manual check per Check Content.
Evidence: grep minlen /etc/security/pwquality.conf /etc/security/pwquality.conf.d/*.conf returned:
  /etc/security/pwquality.conf:minlen = 12
  grep: /etc/security/pwquality.conf.d/*.conf: No such file or directory
No drop-in configuration overrides the value.
Required: minlen of 15 or greater, uncommented.
Actual: minlen = 12.
Result: Open - passwords can be created with fewer than 15 characters.
Verified: 2026-10-16 14:30 UTC on app-server-01.example by PS
```

Comments (separate field):

```
POA&M item 2026-Q4-012; target remediation within 30 days. Remediation: set minlen = 15 in /etc/security/pwquality.conf.
```

### Not a Finding: V-258223, audit records for changes to /etc/shadow (CAT II)

The rule expects the syscall form of the audit rule for both architectures. A `-w /etc/shadow`
watch rule is a different form and doesn't match the Check Content, so it would draw a reviewer's
question.

```
Method: Manual check per Check Content.
Evidence: sudo auditctl -l | egrep '(/etc/shadow)' returned:
  -a always,exit -F arch=b32 -F path=/etc/shadow -F perm=wa -k identity
  -a always,exit -F arch=b64 -F path=/etc/shadow -F perm=wa -k identity
Required: An active audit rule for /etc/shadow returned by auditctl, not commented out.
Actual: Rules for both b32 and b64 are loaded in the running kernel.
Result: Not a Finding - account changes affecting /etc/shadow generate audit records.
Verified: 2026-10-16 14:45 UTC on app-server-01.example by PS
```

### Not Applicable: V-258040, wireless network adapters (CAT II)

```
Method: Applicability review per Check Content.
Applicability condition: "This requirement is Not Applicable for systems that do not have physical wireless network radios."
Evidence: The system is a virtual machine in an AWS GovCloud (US) enclave. nmcli device status returned:
  DEVICE  TYPE      STATE      CONNECTION
  eth0    ethernet  connected  System eth0
  lo      loopback  unmanaged  --
No wifi or wifi-p2p devices are present.
Result: Not Applicable - the system has no physical wireless network radios.
Verified: 2026-10-16 15:00 UTC on app-server-01.example by PS
```
