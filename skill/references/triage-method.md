# Triage method

How to turn a checklist of hundreds of rules into an ordered work queue the user can actually get
through.

## 1. Read the shape first

From `get_summary` and a couple of `list_findings` calls, establish:

- **Totals by status and CAT.** CAT I is high, II medium, III low. The CAT shown already reflects any
  severity override.
- **Untouched findings.** Rules still Not Reviewed with empty Finding Details are where the work is.
- **Suspect statuses.** Not a Finding or Not Applicable with empty Finding Details is a red flag: a
  reviewer will reject it. Count these separately and offer to fix them (workflow D).
- **Multiple STIGs or assets.** If several checklists are loaded, triage per asset, but group shared
  evidence across them (the same domain policy often answers rules on every member server).

## 2. Apply automation before manual work

If the user has SCAP/XCCDF results, apply them first (`apply_xccdf_results`). Then explain what's
left:

- `pass` sets Not a Finding, `fail` sets Open, and `notapplicable` sets Not Applicable. `error`,
  `unknown`, `notchecked` and similar leave the finding untouched, so it's still the user's.
- A SCAP pass is evidence for a *technical* setting. It doesn't satisfy a rule that also requires
  documentation, an organizational decision, or an interview. Flag those for manual follow-up even
  when SCAP marked them.
- SCAP results are point-in-time, so ask the user when the scan ran. The note ckl-mcp adds to Finding
  Details (`[date] SCAP result '...' applied from ...`) records when the results were *applied*, not
  when the scan ran. Never present that date as the scan date, and never write a scan date into the
  record unless the user gave it to you.

## 3. Order the queue

1. CAT I Open: confirm each one is real (not a false positive), since these drive the risk picture.
2. CAT I Not Reviewed.
3. CAT II Open, then CAT II Not Reviewed.
4. CAT III.
5. Last, the cleanup of suspect statuses (from step 1).

Within a band, put quick wins first: rules one command can settle.

## 4. Classify each rule by how it's verified

Read the Check Content and tag each rule:

| Type | Recognize it by | Evidence the user needs |
|---|---|---|
| **Technical** | A command, registry key, file, setting or config value to inspect | Command output or a screenshot, with the host and date |
| **Documentation** | "Verify the organization has...", "Review the SSP / policy / procedure..." | A named document, version and section; ideally where it's stored |
| **Interview / process** | "Interview the SA / ISSO...", "Determine whether..." | Who was asked, when, and what they said, plus any supporting record |
| **Inherited** | Satisfied by a common control: an enclave, domain, cloud provider or managed service | Which provider or control it's inherited from, and the reference (CRM, SSP section, agreement) |

Mixed rules exist. Treat them as needing both kinds of evidence.

## 5. Batch the evidence collection

Group rules so the user collects evidence once:

- **Same command family:** many audit-policy, password-policy or service rules can be answered by
  one export (for example a full policy dump) reviewed against several rules.
- **Same document:** one policy or SSP section frequently answers a run of documentation rules. Ask
  for it once and cite it in each finding.
- **Same applicability fact:** "this system is not a domain controller" or "no web server is
  installed" can make a whole cluster N/A. Confirm the fact once, then apply it rule by rule, each
  with its own justification (see the N/A reference).

When you batch, still record **per-rule** Finding Details. A reviewer reads one rule at a time.

## 6. Present the queue

A compact table the user can work down:

| # | Vuln ID | Title (short) | CAT | Status | Verify by | Group |
|---|---|---|---|---|---|---|

Offer to start at row 1, or let the user pick. Re-show the remaining count every few findings.

### Field Triage Heuristics & SCAP Reconciliation

1. **Reconciling Automated SCAP vs. Manual Requirements:**
   * Automated SCAP scanners check static file patterns, not operational context. Always cross-check automated SCAP "Failures" against central identity infrastructure (e.g., SSSD/FreeIPA/Active Directory) where password policies are enforced centrally rather than in local flat files.
     Central enforcement explains a result; it doesn't change it. When the Check Content examines a local file, the rule is judged on that file unless the rule's own text says otherwise (V-258056 is one that does; see the N/A reference).
   * If SCAP flags a local `/etc/pam.d/system-auth` setting, verify if `authselect` is in use. Modifying files directly without `authselect` will be overwritten during package updates.
     authselect tells you *how to fix* a finding, not whether it is real. If the Check Content's command returns the offending setting (for example `nullok` in `system-auth`), the finding stands whether or not authselect manages the file. Don't describe such a SCAP failure as a likely false positive.

2. **Common GovCloud & Enterprise Inheritance:**
   * When deploying in AWS GovCloud (US) or Azure Government enclaves, network-level and physical controls (e.g., border firewall filtering, physical media disposal, hardware maintenance) are inherited from the cloud service provider's FedRAMP High authorization package.
   * Document the CSP's FedRAMP Package ID in the Finding Details rather than attempting manual OS-level checks.

3. **Cat I Triage Priority:**
   * Immediately filter for Category I checks. In the RHEL 9 STIG (V2R10) these include, for example:
     an FTP server package installed (V-257826); blank or null passwords allowed through `nullok`
     (V-258094) or by SSHD (V-257984); FIPS mode not enabled (V-258230); and SSH server ciphers or MACs
     that aren't FIPS 140-3 validated (V-257989, V-257991). Severity varies between STIGs and
     releases, so read the CAT from the checklist rather than assuming it: `telnet-server`, for
     instance, is CAT II (V-257831) in RHEL 9.
   * A single Cat I finding prevents authorization and must be mitigated before proceeding to Cat II
     bulk checks.
