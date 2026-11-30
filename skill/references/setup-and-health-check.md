# Setup and health check

Run this at the start of every session. If everything is in place it's a single tool call, and the
user only sees one line ("ckl-mcp is connected, ready when you are").

This skill makes **no network calls of its own**. If ckl-mcp isn't installed, the user downloads it
themselves from the link below; you never download or run a program on their behalf.

## Step 1: are the checklist tools available?

Look at the tools you have. The ckl-mcp server provides these 15 tools (your client may add a
prefix such as `mcp__ckl__`):

`load_checklists`, `new_from_benchmark`, `list_checklists`, `close_checklists`, `get_summary`,
`list_findings`, `get_finding`, `update_finding`, `bulk_update_findings`, `update_asset`,
`apply_xccdf_results`, `merge_prior_assessment`, `save_checklist`, `export_excel_report`,
`compare_checklists`

- **All present:** go to step 2.
- **None present:** ckl-mcp is either not installed, or registered but failing to start. Your client
  may tell you a server named `ckl` failed; if so, or if the user says they've already installed it,
  go to [Troubleshooting](#troubleshooting). Otherwise go to [Install ckl-mcp](#install-ckl-mcp). If
  you can't tell, ask the user one question: have they installed and registered it yet?
- **Some missing** (for example no `merge_prior_assessment`): the installed version is too old. Ask
  the user to update to the latest release (same steps as installing) and restart their client.

## Step 2: does the server answer?

Call `list_checklists` with no arguments.

| Result | Meaning | What to do |
|---|---|---|
| `[]` or a list of documents | Healthy | Tell the user it's connected. If documents are already loaded, mention them by id and file name, then continue. |
| A timeout, or "server not found / disconnected" | The client can't start the program | Go to [Troubleshooting](#troubleshooting). |
| Any other error | Unexpected | Show the user the error text verbatim and go to [Troubleshooting](#troubleshooting). |

Don't call any editing tool as a test. The health check must never change a file.

## Step 3: one-time safety note (first session only)

Tell the user, in two or three short sentences:

- **Practice on copies.** Work on a copy of the checklist until they trust the workflow. For a
  look-only first pass, they can start ckl-mcp with `--read-only`.
- **Scope file access.** `--root <folder>` limits which files the server can touch at all.
- **Know where the data goes.** Checklist content you read is sent to their AI provider, so they
  should only use checklists they're permitted to share with that provider.

Then continue with what they asked for.

## Install ckl-mcp

Tell the user what's happening in one sentence ("This skill uses ckl-mcp, a free open-source tool
that reads and writes STIG checklists on your machine; it needs a one-time install"), then walk them
through these steps.

1. **Download** the latest release from <https://github.com/AthenaCyberDefense/ckl-mcp/releases/latest>.
   Pick the **stdio** build (file names start with `CklMcp-`, not `CklMcp-Http-`):

   | Platform | File |
   |---|---|
   | Windows 10/11 x64 | `CklMcp-<version>-win-x64-self-contained.zip` (no .NET needed) |
   | Linux x64 | `CklMcp-<version>-linux-x64-self-contained.tar.gz` |
   | macOS, Apple silicon | `CklMcp-<version>-osx-arm64-self-contained.tar.gz` |

   Other platforms can build from source (instructions are in the ckl-mcp README).

2. **Unpack** it somewhere permanent (not Downloads), for example `C:\tools\ckl-mcp\` or
   `~/tools/ckl-mcp/`.
   - Linux/macOS: `chmod +x CklMcp.Server`
   - macOS: if Gatekeeper blocks it, `xattr -d com.apple.quarantine CklMcp.Server`. The macOS
     build isn't code-signed.

3. **Check that it runs:** `CklMcp.Server --help` should print the usage text. (Run it with
   `--help`; without it the program waits silently for a client, which looks like a hang.)

4. **Register it with their AI client.** Use the snippet for their client from
   [client configuration](mcp-client-config.md). Ask which client they use if you don't know.

5. **Restart the client completely** (quit it, not just the chat) and start a new conversation. Most
   clients only read MCP configuration at startup.

6. Run this health check again.

## Troubleshooting

Work through these in order and stop at the first one that fixes it.

**Diagnose by asking, not by searching.** Don't go looking through the user's machine for
configuration files, and don't open their client configuration (for example `~/.claude.json`,
`claude_desktop_config.json`, `~/.codex/config.toml`, `mcp.json`) unless they ask you to. Those files
configure every server they use and can contain credentials for other services. Instead, ask the user
to paste just their `ckl` entry, and to run the `--help` check in step 2 themselves.

1. **The path is wrong.** The configured `command` must be the full path to the executable, including
   `.exe` on Windows. In JSON on Windows, use forward slashes (`C:/tools/ckl-mcp/CklMcp.Server.exe`)
   or doubled backslashes.
2. **It won't start because of an option.** ckl-mcp rejects unknown options (a typo like `--readonly`
   makes it exit). Run the exact command and arguments from the config in a terminal, with `--help`
   added, and fix any "Unknown option" error. The only options are `--read-only` and `--root <dir>`.
3. **A `--root` folder doesn't exist.** The server refuses to start. Create the folder or fix the path.
4. **The client wasn't fully restarted**, or the old conversation is still open. Quit the app
   completely and start a fresh chat.
5. **Windows SmartScreen or antivirus blocked it.** Ask the user to check, and to allow the file only
   if it was downloaded from the official releases page above.
6. **Still stuck.** Ask the user to open an issue at <https://github.com/AthenaCyberDefense/ckl-mcp/issues>
   with their OS, client, the config snippet (with paths, no secrets), and the `--help` output.

Don't continue the assessment while the tools are missing. Instead, offer what you can do without
them: explain a STIG rule the user pastes in, or help write up evidence they paste in, with the clear
caveat that nothing will be saved to a checklist.

**Don't read or parse the `.ckl` / `.cklb` file yourself as a stand-in**, and don't offer to, even if
you have file tools. It bypasses the protections the user chose for ckl-mcp (`--root` and
`--read-only`), and a checklist is megabytes of XML or JSON that is easy to misread, so a triage built
that way can't be trusted. Getting ckl-mcp working is the faster path.
