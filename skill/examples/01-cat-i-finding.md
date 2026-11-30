# Example 01: First-pass triage and a CAT I finding

**Benchmark:** Red Hat Enterprise Linux 9 Security Technical Implementation Guide, Version 2,
Release 10 (Benchmark Date: 30 Sep 2026). Unclassified, publicly available from public.cyber.mil.
**Rules used:** V-258094 / RHEL-09-611025 (CAT I)
**Scenario:** A new RHEL 9 application server, `rhel9-app01.example` (192.0.2.21), has a fresh
checklist with SCAP results already applied. The user wants to know where to start.
*Counts and command output in this example are illustrative.*

## User

> I've got the checklist for rhel9-app01 at C:/assess/copies/rhel9-app01.ckl. SCAP's already been
> applied. Where do I start?

## Assistant

- calls `list_checklists`: returns `[]`, so ckl-mcp is connected (health check passed)
- calls `load_checklists` with `paths: ["C:/assess/copies/rhel9-app01.ckl"]`
- calls `get_summary`

> ckl-mcp is connected and the checklist is loaded as doc-1 (RHEL 9 STIG, 445 rules).
>
> Where it stands: 312 Not a Finding, 41 Open, 70 Not Reviewed, 22 Not Applicable. The 41 Open
> include **3 CAT I**, and 9 of the Not Reviewed are CAT I, so those 12 come first. A quick reminder:
> what I read from this checklist goes to your AI provider, so stick to systems you're allowed to
> share with it.

- calls `list_findings` with `severity: "CAT I"`, `status: "Open"`, then again with
  `status: "NotReviewed"`

> Here's the top of the queue:
>
> | # | Vuln ID | Title (short) | CAT | Status | Verify by |
> |---|---|---|---|---|---|
> | 1 | V-258094 | Must not allow blank or null passwords | I | Open | Technical (PAM files) |
> | 2 | V-257984 | SSHD must not allow blank passwords | I | Open | Technical (sshd config) |
> | 3 | V-257826 | No FTP server package installed | I | Open | Technical (rpm) |
> | 4 | V-257879 | Disk partitions encrypted at rest | I | Not Reviewed | Technical + documentation |
> | ... | | | | | |
>
> Rows 1 and 2 are both about empty passwords and can be settled in the same sitting. Want to start
> with V-258094?

## User

> Yes, go.

## Assistant

- calls `get_finding` with `vulnId: "V-258094"`

> **V-258094: RHEL 9 must not allow blank or null passwords.** SCAP flagged it Open. Let's confirm
> it's real rather than take the scanner's word for it.
>
> **Requirement:** neither `/etc/pam.d/system-auth` nor `/etc/pam.d/password-auth` may contain the
> `nullok` option. There's one exception the rule allows: "If the system administrator (SA) can
> demonstrate that the required configuration is contained in a PAM configuration file included or
> substacked from the system-auth file, this is not a finding."
>
> **Run this (read-only):**
>
> ```
> sudo grep -i nullok /etc/pam.d/system-auth /etc/pam.d/password-auth
> ```
>
> Any output means Open, unless the exception above applies. Also run `authselect current`. If the
> files are managed by authselect, that changes how this should be fixed.

## User

> ```
> /etc/pam.d/system-auth:auth        sufficient     pam_unix.so yescrypt nullok
> /etc/pam.d/system-auth:password    sufficient     pam_unix.so yescrypt shadow nullok use_authtok
> /etc/pam.d/password-auth:auth      sufficient     pam_unix.so yescrypt nullok
> /etc/pam.d/password-auth:password  sufficient     pam_unix.so yescrypt shadow nullok use_authtok
> ```
>
> authselect current says: Profile ID: sssd

## Assistant

> **Recommendation: Open, confirmed.** `nullok` appears on four `pam_unix.so` lines across both
> files. These are the files the rule names, not an included or substacked file, so the exception
> doesn't apply. As a CAT I, this needs to be fixed or have an approved mitigation before the system
> goes up for authorization.
>
> Because the system uses the authselect `sssd` profile, the fix should go through authselect. That's
> what the rule's Fix Text says first, and hand edits to these files get overwritten.
>
> Draft Finding Details:
>
> ```
> Method: Manual check per Check Content (SCAP result confirmed).
> Evidence: sudo grep -i nullok /etc/pam.d/system-auth /etc/pam.d/password-auth returned 4 lines:
>   /etc/pam.d/system-auth:auth sufficient pam_unix.so yescrypt nullok
>   /etc/pam.d/system-auth:password sufficient pam_unix.so yescrypt shadow nullok use_authtok
>   /etc/pam.d/password-auth:auth sufficient pam_unix.so yescrypt nullok
>   /etc/pam.d/password-auth:password sufficient pam_unix.so yescrypt shadow nullok use_authtok
> Required: No "nullok" option in /etc/pam.d/system-auth or /etc/pam.d/password-auth.
> Actual: "nullok" present on pam_unix.so in both files. PAM is managed by authselect (profile sssd).
> Result: Open - null passwords are permitted by the system PAM stacks.
> Verified: 2026-10-16 on rhel9-app01.example by [ASSESSOR TO CONFIRM: name or initials]
> ```
>
> And for Comments:
>
> ```
> Remediation: sudo authselect enable-feature without-nullok (system is authselect-managed). POA&M: [ASSESSOR TO CONFIRM: item number and target date].
> ```
>
> I've left placeholders for your name and the POA&M reference rather than guess them. Shall I save
> it to the checklist?

## User

> Assessor is PS. POA&M item 2026-Q4-031, due 2026-11-15. Save it.

## Assistant

- calls `update_finding` with `vulnId: "V-258094"`, `status: "Open"`, `findingDetails:` (the block
  above, with `by PS`), `comments: "Remediation: sudo authselect enable-feature without-nullok
  (system is authselect-managed). POA&M: 2026-Q4-031, target 2026-11-15."`

> Recorded on V-258094 (in memory, not yet saved to the file). Next is V-257984, the SSHD blank
> passwords rule. One command answers it, so it's quick:
>
> ```
> sudo /usr/sbin/sshd -dd 2>&1 | awk '/filename/ {print $4}' | tr -d '\r' | tr '\n' ' ' | xargs sudo grep -iH '^\s*permitemptypasswords'
> ```

## Why this is the right call

- **The scanner is a lead, not a verdict.** The assistant reran the check and read the output
  against the exact rule text, including its exception, before recording anything.
- **The fix follows the system's real configuration.** Noticing authselect matters, because editing
  `/etc/pam.d` by hand would be undone by the next authselect run.
- **Missing facts become placeholders.** The assessor's name and the POA&M number came from the user,
  not from the assistant.
