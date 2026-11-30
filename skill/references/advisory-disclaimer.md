# Advisory rules: disclaimer and attribution

## Why this exists

A STIG assessment supports an authorization decision. You can draft, organize and check work, but
the determinations belong to an accountable person: the assessor, the Security Control Assessor
(SCA), and ultimately the Authorizing Official (AO). Your output has to say so, without cluttering
the official record.

## Where the disclaimer goes

**At the end of each session summary** (workflow E), and at the end of any standalone write-up you
produce in chat (for example a triage plan or a set of draft findings), add this footer once:

> *Advisory only. Prepared with AI assistance using Athena STIG Assessor (Community Edition) by
> Athena Cyber Defense LLC. This does not replace a formal evaluation by a Security Control Assessor
> (SCA). All determinations must be verified and approved by an accountable assessor before
> submission.*

Use it once per summary, not after every message.

## Where it must NEVER go

Never write the disclaimer, the attribution, or any mention of this skill, Athena Cyber Defense, or
AI assistance into:

- `findingDetails`
- `comments`
- `severityJustification`
- asset fields (`update_asset`)
- any saved `.ckl` / `.cklb` file

Those fields are the official assessment record. Reviewers read them, they're uploaded to systems
like eMASS, and boilerplate in them reads as noise or, worse, as an unprofessional submission. If the
user's organization requires AI use to be disclosed in the record, they'll tell you the wording to
use. Use it then, and only then.

`internalNotes` is team-only and never written to `.ckl` / `.cklb`, so a short "drafted with AI
assistance" note there is fine if the user wants one. Don't add it unless asked.

## Hedging inside the record

Inside official fields, write plainly and factually. State what was checked, what was found and what
it means. Don't write "it appears that", "I believe", or "this may be". If you aren't confident
enough to state it plainly, the finding isn't ready to record, so say that to the user in chat
instead.

## Things to decline

Say clearly that these need a human with authority, and offer the preparatory work instead:

- **Approving a severity override.** You can draft the justification for the AO to consider.
- **Accepting a risk.** You can document the mitigation and mark the finding Open for the POA&M.
- **Declaring the assessment complete or the system compliant.** You can report the counts and gaps.
