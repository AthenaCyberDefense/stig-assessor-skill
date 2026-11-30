# Contributing

Thanks for helping improve Athena STIG Assessor. Bug reports, corrections to STIG guidance, and new
worked examples are all welcome. Please open an issue first for larger changes.

## Layout

```
skill/                      everything in here ships (except names starting with "_")
  SKILL.md                  entry point: frontmatter, rules, workflows
  references/               loaded on demand by the agent
    setup-and-health-check.md
    mcp-client-config.md
    triage-method.md
    finding-details-and-evidence.md
    not-applicable-justifications.md
    advisory-disclaimer.md
  examples/                 worked examples (public DISA benchmark text, synthetic hosts)
    _TEMPLATE.md            author template, not shipped
scripts/package.ps1         validate and build the skill zip
dist/                       build output (git-ignored)
```

## Build

```
./scripts/package.ps1 -Version 0.1.0
```

This produces `dist/athena-stig-assessor-0.1.0.zip` with `SKILL.md` at the zip root. It refuses to
build if the frontmatter is invalid, a link is broken, or a `TODO (author)` marker is left in. Use
`-AllowTodo` for a local preview build.

## Content rules

- **Accuracy over coverage.** Rule IDs, titles, applicability conditions and CAT levels must match the
  DISA benchmark they cite, quoted verbatim. Name the benchmark version and release.
- **Examples use public, synthetic data only:** rule text from publicly released DISA benchmarks,
  `.example` hostnames, and RFC 5737 IP addresses (192.0.2.0/24, 198.51.100.0/24, 203.0.113.0/24).
  Never contribute real assessment data.
- **Official checklist fields stay clean.** The advisory footer and attribution appear in chat only,
  never in Finding Details, Comments or saved checklists. See
  `skill/references/advisory-disclaimer.md`.
- **No network calls or scripts in the skill.** Installing ckl-mcp is a step the user performs.
- **No sales pitches** in the skill content.

## Release checklist

1. All `TODO (author)` sections are written and the examples are complete.
2. Tested end to end against the current ckl-mcp release, including the health check with ckl-mcp
   missing and misconfigured. Record the results in [TESTING.md](TESTING.md).
3. Every example uses only public benchmark text, `.example` hosts and RFC 5737 IPs.
4. `./scripts/package.ps1 -Version X.Y.Z` succeeds; tag the commit `vX.Y.Z`.
5. Keep the marketplace listing description consistent with the `description` in `skill/SKILL.md`.
