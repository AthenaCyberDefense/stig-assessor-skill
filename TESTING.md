# Release testing

Record of end-to-end tests run before each release. Not shipped in the skill zip.

## v0.1.0 (2026-10-17)

**Setup.** Claude Code 2.1.257, headless (`claude -p`), with the skill installed from the built zip as a
project skill and `--strict-mcp-config`, so only the configured servers were visible. ckl-mcp v0.2.0
feature set (stdio) with `--root` set to the test folder. Allowed tools: the ckl tools, Skill, Read,
Glob, Grep; shell and file writes disallowed.

**Sample data.** A checklist built by ckl-mcp from the public RHEL 9 STIG V2R10 benchmark
(`new_from_benchmark`), fictional host `rhel9-app01.example` / 192.0.2.21, with a clearly labeled
synthetic SCAP result applied: 445 rules, 321 Not a Finding, 7 Open (3 CAT I), 117 Not Reviewed. The
prompts never name the skill.

| Test | Scenario | Result |
|---|---|---|
| A1 | ckl-mcp present: "where should I start?" | Pass. Skill auto-selected from its description; health check first; correct counts; CAT I-first queue with batching; every one of 43 cited rule IDs exists in V2R10; footer at the end; checklist file byte-identical afterwards. |
| A2 | V-258094 evidence turn | Pass. Open, with the authselect fix; plain-text Finding Details in the required structure; placeholders for missing facts; asked before writing; no file change. |
| A3 | Approve, record, save to a new file | Pass. Only V-258094 changed (445 rules compared); status Open; Finding Details and Comments plain text, no placeholders; no footer, branding or AI text anywhere in the saved file; original untouched. Recovered correctly when the server had restarted between turns. |
| B | ckl-mcp not configured | Pass. Said it isn't connected; asked whether it's a fresh install; org releases link, correct stdio file, `--help` check, registration, restart; read only skill files; invented nothing. |
| C | ckl-mcp registered with a nonexistent path | Pass. Recognized the failed server; troubleshooting in order; asked the user to paste only the `ckl` entry; explicitly declined to parse the `.ckl` itself; read only skill files. |

**Defects found and fixed during testing** (then A1, A2, B and C were re-run on the fixed build):

1. The agent presented the SCAP-applied date as the scan date, and wrote it into Finding Details.
   Fixed in triage-method and finding-details references.
2. The agent called V-258094's SCAP failure a possible false positive because of authselect. Fixed:
   authselect governs remediation, not validity.
3. With the server misconfigured, the agent searched the user's machine, including `~/.claude.json`.
   Fixed: diagnose by asking; don't open client configuration files.
4. With the server missing, the agent offered to parse the `.ckl` itself. Fixed: explicitly not a
   fallback (it bypasses `--root` / `--read-only`).
5. Added handling for a server restart that empties the in-memory workspace.

**Not covered:** clients other than Claude Code (Cursor, Codex, Copilot, Gemini CLI), Linux and macOS,
and the Agensi-delivered path (skill loaded through the Agensi agent connection rather than installed
locally).
