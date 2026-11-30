# Athena STIG Assessor (Community Edition)

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

An agent skill that works through DISA STIG checklists (`.ckl` / `.cklb`) with you the way an
experienced assessor would. It triages findings by risk, turns manual Check Content into concrete
verification steps, writes evidence-based Finding Details, and justifies Not Applicable determinations
using each rule's own applicability condition.

Free and open source from [Athena Cyber Defense LLC](https://athenacyberdefense.com/), released under
the [MIT License](LICENSE).

It reads and updates checklists through [ckl-mcp](https://github.com/AthenaCyberDefense/ckl-mcp), a
free, open-source MCP server that runs locally on your machine.

## What it does

- **Triage by risk.** CAT I first, with rules grouped so one command or one document settles several,
  and SCAP results applied before manual work.
- **Turn Check Content into steps.** The exact commands or documents to check, what result means
  Not a Finding or Open, and when the rule itself says Not Applicable.
- **Write findings reviewers accept.** Structured, plain-text Finding Details: method, quoted
  evidence, required versus actual, and the determination. It never invents evidence and never marks
  Not a Finding without proof.
- **Keep your record clean.** It drafts and you approve. Nothing is saved until you say so, bulk
  changes are shown before they run, and its advisory note never goes into checklist fields.

## Install

### 1. Install ckl-mcp

Download the stdio build for your platform from the
[ckl-mcp releases](https://github.com/AthenaCyberDefense/ckl-mcp/releases/latest), then register it
with your agent. The [ckl-mcp README](https://github.com/AthenaCyberDefense/ckl-mcp#connect-your-model)
has a snippet for each client. For example, in Claude Code:

```
claude mcp add ckl --scope user -- /path/to/CklMcp.Server --root /path/to/checklists
```

`--root` limits the server to one folder. Add `--read-only` for a look-only first pass.

### 2. Install the skill

Choose one:

- **From Agensi:** add
  [Athena STIG Assessor (Community Edition)](https://agensi.io/skills/athena-stig-assessor-community-edition)
  to an agent connected to Agensi. It's free.
- **From this repository:** copy the `skill/` folder into your agent's skills directory as
  `athena-stig-assessor`. For Claude Code, that's `~/.claude/skills/athena-stig-assessor/` (all
  projects) or `.claude/skills/athena-stig-assessor/` (one project). For other agents that support
  `SKILL.md` skills, see their documentation for the skills location.

Restart your agent after installing either piece.

## Use

Ask in plain language; you don't need to name the skill. For example:

- "Triage the RHEL 9 checklist at `/path/to/host.ckl`. Where should I start?"
- "How do I verify V-258054?"
- "Here's the output from the server. What's the determination? Write it up."
- "These N/A findings have no justification. Make them defensible."

Each session starts with a quick health check that ckl-mcp is connected. If it isn't, the skill walks
you through installing or fixing it. Worked examples are in [skill/examples/](skill/examples/README.md).

## Before you use it on real checklists

- **Work on copies** until you trust the workflow, or start ckl-mcp with `--read-only`.
- **Know where the data goes.** The ckl-mcp stdio server runs locally, with no network code or
  telemetry. (Its optional HTTP server, `CklMcp.Http`, is a separate download that isn't needed
  here.) But checklist content your agent reads is sent to the AI model provider you use. Only use checklists
  you're permitted to share with that provider.
- **It's advisory.** Output does not replace a formal evaluation by a Security Control Assessor (SCA)
  or an Authorizing Official's decision. You remain accountable for every determination.

## Testing

What was tested for each release, and what wasn't, is recorded in [TESTING.md](TESTING.md).

## Contributing

Issues and pull requests are welcome; see [CONTRIBUTING.md](CONTRIBUTING.md).

## License

[MIT](LICENSE). Copyright (c) 2026 Athena Cyber Defense LLC.
