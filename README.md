# Clock PMS+ CLI

Query Clock PMS+ from the terminal: 152 endpoints across bookings, folios, charges, occupancy, room types, and POS — with local SQLite mirror, full-text search, and an MCP server for agents.

Printed by [@PiersThackray](https://github.com/PiersThackray) (DigiGrowthAgency).

## Install

The recommended path installs both the `clock-pp-cli` binary and the `pp-clock` agent skill in one shot:

```bash
npx -y @mvanhorn/printing-press install clock
```

For CLI only (no skill):

```bash
npx -y @mvanhorn/printing-press install clock --cli-only
```

### Without Node

The generated install path is category-agnostic until this CLI is published. If `npx` is not available before publish, install Node or use the category-specific Go fallback from the public-library entry after publish.

### Pre-built binary

Download a pre-built binary for your platform from the [latest release](https://github.com/mvanhorn/printing-press-library/releases/tag/clock-current). On macOS, clear the Gatekeeper quarantine: `xattr -d com.apple.quarantine <binary>`. On Unix, mark it executable: `chmod +x <binary>`.

<!-- pp-hermes-install-anchor -->
## Install for Hermes

From the Hermes CLI:

```bash
hermes skills install mvanhorn/printing-press-library/cli-skills/pp-clock --force
```

Inside a Hermes chat session:

```bash
/skills install mvanhorn/printing-press-library/cli-skills/pp-clock --force
```

## Install for OpenClaw

Tell your OpenClaw agent (copy this):

```
Install the pp-clock skill from https://github.com/mvanhorn/printing-press-library/tree/main/cli-skills/pp-clock. The skill defines how its required CLI can be installed.
```

## Authentication

The Clock PMS+ API uses per-tenant subscription and account paths instead of an API key header — every request is scoped by `subscription_id` and `account_id` in the URL. Pass these as positional arguments to any endpoint command. The `auth.type` for this CLI is `none`; no environment variable is required out of the box.

If your tenant is behind additional headers (basic auth, custom signing), set them in the config file under `[headers]`:

```toml
# ~/.config/clock-pp-cli/config.toml
[headers]
Authorization = "Basic ..."
```

## Quick Start

```bash
# 1. Check the CLI is wired up correctly
clock-pp-cli doctor

# 2. List available API interfaces (base-api, pms-api, pos-api, rest-api)
clock-pp-cli api

# 3. Sync to local SQLite for offline search and analytics
clock-pp-cli sync

# 4. Full-text search across your synced data
clock-pp-cli search "smith"

# 5. Run analytics over the local mirror
clock-pp-cli analytics --type bookings --group-by status
```

## Commands

| Category | Commands | What it does |
|---|---|---|
| Discovery | `api`, `which`, `agent-context` | Browse the 152-endpoint surface; find the command for a capability |
| Endpoints | `base-api`, `pms-api`, `pos-api`, `rest-api` | Direct access to each API interface |
| Sync & search | `sync`, `search`, `tail`, `import` | Local SQLite mirror, FTS5 search, polling tail, JSONL import |
| Analytics | `analytics` | Count / group-by / summary over synced data |
| Workflow | `workflow archive`, `workflow status` | Compound flows that combine multiple API ops |
| Account | `profile`, `feedback`, `doctor`, `version` | Saved flag sets, feedback capture, health check |

Run `clock-pp-cli <command> --help` for every flag and argument.

## Output Formats

```bash
# Human-readable table (default in terminal, JSON when piped)
clock-pp-cli api pms-api

# JSON for scripting and agents
clock-pp-cli api pms-api --json

# Filter to specific fields
clock-pp-cli sync --json --select resource,count,duration_ms

# CSV (table and array responses)
clock-pp-cli analytics --type bookings --group-by status --csv

# Compact mode — id/name/status/timestamps only, for minimal tokens
clock-pp-cli search "smith" --compact

# Dry run — show the request without sending
clock-pp-cli base-api <subscription_id> <account_id> --dry-run

# Agent mode — JSON + compact + no prompts in one flag
clock-pp-cli search "smith" --agent
```

## Cookbook

```bash
# Discover an endpoint by capability before browsing the full surface
clock-pp-cli which "charge log"

# Sync a single resource type (faster iteration than full sync)
clock-pp-cli sync --resource bookings

# Resume after a partial sync — only fetches what's new
clock-pp-cli sync

# Search the local mirror only (no network)
clock-pp-cli search "balance" --data-source local

# Group bookings by status, output CSV for a spreadsheet
clock-pp-cli analytics --type bookings --group-by status --csv

# Top 10 most frequent rate plans
clock-pp-cli analytics --type bookings --group-by rate_plan_id --limit 10 --json

# Stream live changes by polling every 30s
clock-pp-cli tail --resource bookings --interval 30s

# Save a profile so you don't retype subscription/account every time
clock-pp-cli profile set tenant-a --flag subscription_id=42 --flag account_id=7
clock-pp-cli base-api --profile tenant-a

# Pipe output to a webhook for downstream processing
clock-pp-cli sync --json --deliver webhook:https://example.com/hook

# Bulk-import bookings from a JSONL file
clock-pp-cli import --resource bookings --file ./bookings.jsonl

# Browse every endpoint exposed for the pms-api interface
clock-pp-cli api pms-api

# Health check that fails CI on stale data
clock-pp-cli doctor --fail-on stale
```

## Agent Usage

This CLI is designed for AI agent consumption:

- **Non-interactive** — never prompts, every input is a flag
- **Pipeable** — `--json` output to stdout, errors to stderr
- **Filterable** — `--select id,name` returns only the fields you need
- **Previewable** — `--dry-run` shows the request without sending
- **Explicit retries** — `--idempotent` for create retries, `--ignore-missing` for delete retries
- **Confirmable** — `--yes` for non-interactive confirmation of destructive actions
- **Offline-friendly** — sync/search commands use the local SQLite store when available
- **Agent-safe by default** — no colors or formatting unless `--human-friendly` is set

Exit codes: `0` success, `2` usage error, `3` not found, `5` API error, `7` rate limited, `10` config error.

## Use with Claude Code

Install the focused skill — it auto-installs the CLI on first invocation:

```bash
npx skills add mvanhorn/printing-press-library/cli-skills/pp-clock -g
```

Then invoke `/pp-clock <query>` in Claude Code. The skill is the most efficient path — Claude Code drives the CLI directly without an MCP server in the middle.

<details>
<summary>Use as an MCP server in Claude Code (advanced)</summary>

If you'd rather register this CLI as an MCP server in Claude Code, install the MCP binary first:


Install the MCP binary from this CLI's published public-library entry or pre-built release.

Then register it:

```bash
claude mcp add clock clock-pp-mcp
```

</details>

## Use with Claude Desktop

This CLI ships an [MCPB](https://github.com/modelcontextprotocol/mcpb) bundle — Claude Desktop's standard format for one-click MCP extension installs (no JSON config required).

To install:

1. Download the `.mcpb` for your platform from the [latest release](https://github.com/mvanhorn/printing-press-library/releases/tag/clock-current).
2. Double-click the `.mcpb` file. Claude Desktop opens and walks you through the install.

Requires Claude Desktop 1.0.0 or later. Pre-built bundles ship for macOS Apple Silicon (`darwin-arm64`) and Windows (`amd64`, `arm64`); for other platforms, use the manual config below.

<details>
<summary>Manual JSON config (advanced)</summary>

If you can't use the MCPB bundle (older Claude Desktop, unsupported platform), install the MCP binary and configure it manually.


Install the MCP binary from this CLI's published public-library entry or pre-built release.

Add to your Claude Desktop config (`~/Library/Application Support/Claude/claude_desktop_config.json`):

```json
{
  "mcpServers": {
    "clock": {
      "command": "clock-pp-mcp"
    }
  }
}
```

</details>

## Health Check

```bash
clock-pp-cli doctor
```

Verifies configuration and connectivity to the API. Use `--fail-on stale` or `--fail-on error` in CI.

## Configuration

Config file: `~/.config/clock-pp-cli/config.toml`

Local data: `~/.local/share/clock-pp-cli/data.db` (synced SQLite mirror used by `search`, `analytics`, and `--data-source local`).

Static request headers can be configured under `[headers]`; per-command header overrides take precedence.

## Troubleshooting

**Not found errors (exit code 3)**
- Check the resource ID is correct
- Run `clock-pp-cli api <interface>` to confirm available endpoints

**API errors (exit code 5)**
- Run `clock-pp-cli doctor` to surface the underlying problem (auth, network, base URL)
- Re-run with `--dry-run` to inspect the exact request the CLI would send

**Rate limited (exit code 7)**
- Add `--rate-limit 2` to cap requests per second
- Sync once and serve subsequent reads from the local mirror (`--data-source local`)

**Config errors (exit code 10)**
- Confirm `~/.config/clock-pp-cli/config.toml` is valid TOML
- Pass `--config <path>` to override the default location

## HTTP Transport

This CLI uses Chrome-compatible HTTP transport for browser-facing endpoints. It does not require a resident browser process for normal API calls.

---

Generated by [CLI Printing Press](https://github.com/mvanhorn/cli-printing-press)
