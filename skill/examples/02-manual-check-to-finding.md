# Example 02: Verifying a manual check

**Benchmark:** Red Hat Enterprise Linux 9 Security Technical Implementation Guide, Version 2,
Release 10 (Benchmark Date: 30 Sep 2026). Unclassified, publicly available from public.cyber.mil.
**Rules used:** V-258054 / RHEL-09-411075 (CAT II)
**Scenario:** Same server as example 01, `rhel9-app01.example` (192.0.2.21). The SCAP scan returned
an error for this rule, so it's still Not Reviewed and needs a manual check.
*Command output in this example is illustrative.*

## User

> How do I check V-258054?

## Assistant

- calls `get_finding` with `vulnId: "V-258054"`

> **V-258054: RHEL 9 must automatically lock an account when three unsuccessful logon attempts
> occur.**
>
> **Requirement:** `/etc/security/faillock.conf` must set `deny` to 3 or less, but not 0 (0 disables
> lockout entirely). It's a finding if the option "is not set to "3" or less (but not "0"), is
> missing or commented out."
>
> **Run this (read-only):**
>
> ```
> grep 'deny =' /etc/security/faillock.conf
> ```
>
> **Reading the result:**
>
> - `deny = 1`, `deny = 2` or `deny = 3` on an uncommented line: Not a Finding.
> - `deny = 0`, anything above 3, or no output: Open.
> - Watch out for `# deny = 3`. That grep matches commented lines too, and RHEL 9 ships the file with
>   the option commented out, so a match isn't automatically a pass. Paste the whole line.
>
> This rule doesn't have a Not Applicable condition.
>
> A related rule, V-258095, checks that `pam_faillock.so` is actually in the PAM stack, which is
> what makes this setting take effect. It's a separate rule, so I'll queue it next rather than fold
> it in here.

## User

> ```
> $ grep 'deny =' /etc/security/faillock.conf
> deny = 3
> ```

## Assistant

> **Recommendation: Not a Finding.** The line is uncommented and sets `deny` to 3, which is within
> the allowed range (1 to 3).
>
> Draft Finding Details:
>
> ```
> Method: Manual check per Check Content (SCAP returned error).
> Evidence: grep 'deny =' /etc/security/faillock.conf returned: deny = 3 (line not commented).
> Required: "deny" set to 3 or less, but not 0, and not missing or commented out.
> Actual: deny = 3.
> Result: Not a Finding - accounts lock after three unsuccessful logon attempts.
> Verified: 2026-10-16 on rhel9-app01.example by PS
> ```
>
> Want me to record it? The existing Finding Details only hold the SCAP error note. I'll replace
> that, since it no longer describes how this was determined, unless you'd like to keep it.

## User

> Replace it. Record it.

## Assistant

- calls `update_finding` with `vulnId: "V-258054"`, `status: "NotAFinding"`, `findingDetails:` (the
  block above)

> Recorded (in memory, not yet saved). Next is V-258095, which checks that `pam_faillock.so` is
> configured in `/etc/pam.d/system-auth`.

## Variation: the commented-out default

If the user had pasted this instead:

```
$ grep 'deny =' /etc/security/faillock.conf
# deny = 3
```

the assistant would recommend **Open**: the check text says a commented-out line is a finding, and
the default (no `deny` set) does not meet the requirement. The Finding Details would read:

```
Method: Manual check per Check Content (SCAP returned error).
Evidence: grep 'deny =' /etc/security/faillock.conf returned: # deny = 3 (commented out).
Required: "deny" set to 3 or less, but not 0, and not missing or commented out.
Actual: The deny option is commented out; no lockout threshold is configured in faillock.conf.
Result: Open - the required account lockout threshold is not configured.
Verified: 2026-10-16 on rhel9-app01.example by PS
```

## Why this is the right call

- **The steps come from the rule, plus the one trap it hides.** The check command matches commented
  lines, and the assistant said so before the user ran it.
- **Each rule stands on its own.** The related PAM-stack rule is queued as a separate finding instead
  of being assumed from this one.
- **Superseded text is replaced, with the user's agreement.** The old SCAP error note no longer
  described the determination, and the assistant asked before discarding it.
