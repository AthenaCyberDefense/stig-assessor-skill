<!--
AUTHOR TEMPLATE. Not shipped: the package script excludes files whose names start with "_".

Copy this to 0N-<topic>.md and fill it in. Rules for every example:
- Rule IDs, titles, Check Content and Fix Text must be QUOTED from a public DISA benchmark downloaded
  from https://public.cyber.mil/stigs/downloads/. Record the benchmark name, version and release in
  the header below. Only quote the rules the example uses; never bundle a whole benchmark.
- Confirm the benchmark's distribution statement allows public release (most say "Distribution A").
- Hosts: use *.example names (e.g. web01.example). IPs: only 192.0.2.0/24, 198.51.100.0/24,
  203.0.113.0/24 (RFC 5737). People: roles, not names ("the system administrator").
- Command output must be realistic for that OS, but made up for the example; say so in the header.
- Finding Details in examples must follow references/finding-details-and-evidence.md exactly, and
  must NOT contain the advisory footer (see references/advisory-disclaimer.md).
-->

# Example: <title>

**Benchmark:** <name>, Version <n>, Release <n> (<date>), public release
**Rules used:** <Vuln ID> (<CAT>), ...
**Scenario:** <one or two sentences; fictional host web01.example / 192.0.2.10>
*Command output in this example is illustrative.*

## User

> <what the user asks>

## Assistant

<what the assistant says and which tools it calls, in order, e.g.>

- calls `get_finding` with `vulnId: "<id>"`
- <restates the requirement, gives verification steps>

## User

> <pastes evidence>

## Assistant

<determination and reasoning, then the draft Finding Details:>

```
Method: ...
Evidence: ...
Required: ...
Actual: ...
Result: ...
Verified: ...
```

- calls `update_finding` with `status: "<...>"`, `findingDetails: "<the block above>"` (after approval)

## Why this is the right call

<two or three sentences a learner would take away>
