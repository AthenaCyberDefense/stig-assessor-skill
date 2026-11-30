# Example 03: A defensible Not Applicable, and one that isn't

**Benchmark:** Red Hat Enterprise Linux 9 Security Technical Implementation Guide, Version 2,
Release 10 (Benchmark Date: 30 Sep 2026). Unclassified, publicly available from public.cyber.mil.
**Rules used:** V-258023 / RHEL-09-271065 (CAT II), V-258068 / RHEL-09-412035 (CAT II)
**Scenario:** `rhel9-db01.example` (192.0.2.34) is a headless database server built from the
Minimal Install. The user wants to clear the graphical-session rules as N/A, then tries to apply the
same reasoning to a rule it doesn't fit.
*Command output in this example is illustrative.*

## User

> This box has no GUI. Mark V-258023 N/A.

## Assistant

- calls `get_finding` with `vulnId: "V-258023"`

> **V-258023: RHEL 9 must automatically lock graphical user sessions after 10 minutes of
> inactivity.**
>
> This one can legitimately be N/A. The rule's own Check Content says: "If the system does not have
> any graphical user interface installed, this requirement is Not Applicable."
>
> The condition is that no GUI is *installed*, not just that it isn't running. So I need evidence
> about what's installed. Please run (read-only):
>
> ```
> systemctl get-default
> rpm -q gdm gnome-shell xorg-x11-server-Xorg
> ```

## User

> ```
> $ systemctl get-default
> multi-user.target
> $ rpm -q gdm gnome-shell xorg-x11-server-Xorg
> package gdm is not installed
> package gnome-shell is not installed
> package xorg-x11-server-Xorg is not installed
> ```

## Assistant

> **Recommendation: Not Applicable.** None of the GNOME display manager, GNOME shell or X server
> packages is installed, and the system boots to a text target. That meets the rule's stated
> condition.
>
> Draft Finding Details:
>
> ```
> Method: Applicability review per Check Content.
> Applicability condition: "If the system does not have any graphical user interface installed, this requirement is Not Applicable."
> Evidence: rpm -q gdm gnome-shell xorg-x11-server-Xorg returned "package ... is not installed" for all three; systemctl get-default returned multi-user.target.
> Result: Not Applicable - no graphical user interface is installed (headless server, Minimal Install).
> Verified: 2026-10-16 on rhel9-db01.example by PS
> ```
>
> The same evidence also answers the other GNOME session-lock rules (for example V-258021,
> V-258022, V-258025 and V-258026). I'll check each one's own N/A sentence before proposing it, and
> show you the list before changing anything.

## User

> Great. And V-258068 too. No GUI, nobody sits at this box.

## Assistant

- calls `get_finding` with `vulnId: "V-258068"`

> I'd hold off on that one. **V-258068: RHEL 9 must automatically exit interactive command shell user
> sessions after 10 minutes of inactivity.** It's about *shell* sessions, including the SSH sessions
> your administrators open, and its Check Content has no Not Applicable condition. A headless server
> still has interactive shells, so "no GUI" doesn't make it N/A. A reviewer would reject that.
>
> It's a quick check instead (read-only):
>
> ```
> sudo grep -i tmout /etc/profile /etc/profile.d/*.sh
> ```
>
> It's Not a Finding if a script in `/etc/profile.d/` sets `TMOUT` to 600 or less, for example
> `declare -xr TMOUT=600`. If it's missing or commented out, it's Open.

## User

> Nothing came back.

## Assistant

> **Recommendation: Open.** No `TMOUT` setting exists in `/etc/profile` or `/etc/profile.d/`.
>
> Draft Finding Details:
>
> ```
> Method: Manual check per Check Content.
> Evidence: sudo grep -i tmout /etc/profile /etc/profile.d/*.sh returned no output.
> Required: TMOUT set to 600 or less in a script in /etc/profile.d/.
> Actual: No TMOUT setting present.
> Result: Open - interactive shell sessions do not time out after inactivity.
> Verified: 2026-10-16 on rhel9-db01.example by PS
> ```
>
> The Fix Text is a two-line file, `/etc/profile.d/tmout.sh`, containing `declare -xr TMOUT=600`, so
> this one is cheap to close. Shall I record both findings?

## Why this is the right call

- **N/A rests on the rule's own words.** V-258023 says when it's N/A. The Finding Details quote that
  sentence and the evidence that meets it.
- **"Installed" was taken literally.** Evidence came from the package database, not from the GUI
  just not running.
- **One fact doesn't clear a whole theme.** "No GUI" covers GUI rules that say so. V-258068 has no N/A
  condition and applies to every interactive shell, so it was checked on its merits.
