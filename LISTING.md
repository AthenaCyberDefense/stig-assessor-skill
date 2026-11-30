# Agensi listing copy

Listing copy for the [Agensi listing](https://agensi.io/skills/athena-stig-assessor-community-edition).
The "Restricted environments" line was updated for the public repository and should be copied to the
live listing at its next edit.
Keep it consistent with the `description` in `skill/SKILL.md`, and keep **every claim below true**:
each trust claim is annotated with how it was verified, so re-check them before each release.

---

**Title:** Athena STIG Assessor (Community Edition)

**Price:** Free

**Short description:**
Triage and assess DISA STIG checklists with your AI agent the way an experienced assessor would:
risk-ordered work queues, concrete verification steps for manual checks, evidence-based Finding
Details, and defensible Not Applicable justifications. Your checklists stay on your machine.

**Long description:**

Athena STIG Assessor turns your coding agent into a careful STIG assessment partner. Point it at a
`.ckl` or `.cklb` checklist and it will:

- **Triage by risk.** CAT I first, with rules grouped so one command or one document settles several
  at once, and SCAP results applied before manual work.
- **Turn Check Content into steps.** Get the exact commands or documents to check, what result means
  Not a Finding, what means Open, and when the rule itself says N/A.
- **Write findings reviewers accept.** Structured Finding Details: method, quoted evidence, required
  versus actual, and the determination. It never invents evidence and never marks Not a Finding
  without proof.
- **Justify N/A properly.** It quotes the rule's own applicability condition and the fact that
  triggers it, and tells you when "N/A" should really be Open with a mitigation.
- **Keep your record clean.** It drafts; you approve. Nothing is saved until you say so, bulk changes
  are shown before they run, and team-only reasoning goes into internal notes that never reach the
  `.ckl` / `.cklb`.

Works in Claude Code, Cursor, VS Code (GitHub Copilot), Codex, Gemini CLI, Claude Desktop and other
MCP-capable agents. It uses the free, open-source (MIT) **ckl-mcp** server
(<https://github.com/AthenaCyberDefense/ckl-mcp>); setup steps and a built-in health check are
included.

**How your data is handled:**

- **Your checklist files stay on your machine.** ckl-mcp reads and writes them locally. It contains
  no network code and no telemetry, needs no account, and sends nothing to Agensi or Athena Cyber
  Defense.
  *Verified 2026-10-16: no networking APIs, URLs or telemetry/analytics packages in the stdio server,
  tools or engine source and dependency graph (ckl-mcp v0.2.0).*
- **The skill itself makes no network calls** and collects nothing.
  *Verified: the skill is instructions only, with no scripts; installing ckl-mcp is a step the user
  performs.*
- **What does leave your machine:** as with anything you show your agent, checklist content the agent
  reads is sent to the AI model provider you use. Use a provider your organization has approved for
  this data.
- **Restricted environments:** ckl-mcp runs fully offline, including on air-gapped networks with a
  locally hosted model. The Agensi copy of this skill is delivered through the Agensi agent
  connection, so using it requires that connection to be reachable and permitted on your network. For
  restricted networks, install the skill from its GitHub repository instead.

**Advisory use:** Output is advisory and does not replace a formal evaluation by a Security Control
Assessor (SCA) or an Authorizing Official's decision.

**Provided by:** Athena Cyber Defense LLC

**Suggested tags:** stig, disa, compliance, security, rmf, assessment, ckl, mcp

---

## Claims deliberately NOT made, and why

| Claim | Why it's out |
|---|---|
| "100% local execution" | The agent's reasoning runs on the buyer's model provider, usually in the cloud, and checklist content goes there. |
| "Zero network calls" (unqualified) | Agensi loads its copy of the skill over the Agensi agent connection each time it's used; true only for ckl-mcp and the skill content. |
| "Air-gap compatible" (for the Agensi copy) | Agensi delivery needs network access. True for ckl-mcp, and for the skill when installed from GitHub with a locally hosted model. |
