# Client configuration

These snippets register the ckl-mcp stdio server, downloaded from
<https://github.com/AthenaCyberDefense/ckl-mcp/releases/latest> (see
[setup and health check](setup-and-health-check.md)).

Replace `/path/to/CklMcp.Server` with the full path to the executable from the install step (on
Windows, include `.exe` and use forward slashes, for example `C:/tools/ckl-mcp/CklMcp.Server.exe`).

Optional arguments go in `args`. The only valid ones are `--read-only` and `--root <folder>`. The
examples below show `--root`, which is recommended: it limits the server to one folder of checklists.

After editing any of these, **quit and restart the client** and start a new conversation.

## Claude Code

```
claude mcp add ckl --scope user -- /path/to/CklMcp.Server --root /path/to/checklists
```

## Claude Desktop

Settings, Developer, Edit Config (`claude_desktop_config.json`):

```json
{
  "mcpServers": {
    "ckl": {
      "command": "/path/to/CklMcp.Server",
      "args": ["--root", "/path/to/checklists"]
    }
  }
}
```

## Cursor

`~/.cursor/mcp.json` (global) or `.cursor/mcp.json` in a project:

```json
{
  "mcpServers": {
    "ckl": {
      "command": "/path/to/CklMcp.Server",
      "args": ["--root", "/path/to/checklists"]
    }
  }
}
```

## VS Code (GitHub Copilot agent mode)

`.vscode/mcp.json` in the workspace, or run **MCP: Add Server**:

```json
{
  "servers": {
    "ckl": {
      "type": "stdio",
      "command": "/path/to/CklMcp.Server",
      "args": ["--root", "/path/to/checklists"]
    }
  }
}
```

## Codex (CLI and desktop)

```
codex mcp add ckl -- /path/to/CklMcp.Server --root /path/to/checklists
```

or in `~/.codex/config.toml` (single quotes keep Windows backslashes literal):

```toml
[mcp_servers.ckl]
command = '/path/to/CklMcp.Server'
args = ['--root', '/path/to/checklists']
startup_timeout_sec = 30
```

## Gemini CLI

`~/.gemini/settings.json`:

```json
{
  "mcpServers": {
    "ckl": {
      "command": "/path/to/CklMcp.Server",
      "args": ["--root", "/path/to/checklists"],
      "timeout": 60000
    }
  }
}
```

## Any other MCP client

Any client that can launch a local stdio MCP server needs the same two things: the command (the full
path to `CklMcp.Server`) and its arguments.
