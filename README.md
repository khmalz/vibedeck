# VibeDeck

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](./LICENSE)
[![Runtime: Bun 1.4+](https://img.shields.io/badge/Bun-1.4%2B-f9f1e1?logo=bun&logoColor=000)](https://bun.sh)
[![Protocol: MCP Streamable HTTP](https://img.shields.io/badge/MCP-Streamable%20HTTP-6e56cf)](https://modelcontextprotocol.io)
[![Database: SQLite](https://img.shields.io/badge/SQLite-WAL%20Mode-003b57?logo=sqlite)](https://sqlite.org)

A self-hosted **MCP server** and local-first **Command Deck UI** for AI-assisted coding. VibeDeck replaces scattered Markdown plans with a **Grouped Fractal Tree** (`module` → `task` → `revision`) and a **Two-Way Review Inspector** so humans and external MCP coding agents stay aligned on plans, scope, rules, and verification.

![VibeDeck Command Deck](./docs/images/screenshot.png)

---

## Why VibeDeck?

- **Isolated Per-Project MCP Endpoints:** Manage multiple repositories from one local server—each project gets its own UUID endpoint (`/mcp/<PROJECT_ID>`) with strict SQLite isolation and zero cross-project leakage.
- **Grouped Fractal Tree:** Organize work hierarchically (`module` → `task` → `revision`) with **By Phase** and **By Status** (`In Progress`, `Needs Review`, `Planned`, `Done`) views plus automatic parent status rollups.
- **Guardrailed Two-Way Review:**
  - **Read-Only Specs by Default:** `title`, `status`, `Plan & Process` (collapsed by default), `scope_files`, `rules`, and `checklist` stay locked behind an explicit **Edit** toggle.
  - **Clear Ownership:** Agents submit permanent read-only **AI Reports**, while humans review with **Plan & Process Feedback**, **Request Revision**, and **Approve (Done)** controls.
- **Real-Time SSE Sync:** The browser UI updates instantaneously via Server-Sent Events whenever an MCP agent or UI action mutates project state.
- **One-Click Client Onboarding:** Generate, copy, or download ready-to-use MCP configs for **Claude Code**, **OpenCode**, and **Antigravity / Generic MCP** right from the UI.

---

## Quick Start (Clone & Run)

### Option 1: Bun (Recommended)

**Prerequisites:** [Bun](https://bun.sh) `v1.4.0+`

```bash
git clone https://github.com/khmalz/vibedeck.git
cd vibedeck
bun install
bun run build
bun run start
```

Open [http://localhost:3333](http://localhost:3333) in your browser.

### Option 2: Docker Compose

**Prerequisites:** [Docker](https://www.docker.com/) with Docker Compose

```bash
git clone https://github.com/khmalz/vibedeck.git
cd vibedeck
docker compose up -d
```

Open [http://localhost:3333](http://localhost:3333) in your browser. SQLite data is persisted in `./data/vibedeck.db` on your host by default.

---

## Connect Your AI Coding Agent

![VibeDeck MCP Onboarding](./docs/images/mcp-onboarding.png)

1. Open [http://localhost:3333](http://localhost:3333) and click **+ Add Project**.
2. Enter a project name and summary to generate an isolated MCP endpoint:
   `http://localhost:3333/mcp/<PROJECT_ID>`
3. Copy the CLI command or download the generated config directly from the modal into your target project workspace:

### Claude Code

Using the CLI:

```bash
claude mcp add --transport http vibedeck http://localhost:3333/mcp/<PROJECT_ID>
```

Or add `.mcp.json` to your project root:

```json
{
  "mcpServers": {
    "vibedeck": {
      "type": "http",
      "url": "http://localhost:3333/mcp/<PROJECT_ID>"
    }
  }
}
```

### OpenCode

Using the CLI:

```bash
opencode mcp add vibedeck --url http://localhost:3333/mcp/<PROJECT_ID>
```

Or add `opencode.json` to your project root:

```json
{
  "$schema": "https://opencode.ai/config.json",
  "mcp": {
    "servers": {
      "vibedeck": {
        "type": "remote",
        "url": "http://localhost:3333/mcp/<PROJECT_ID>",
        "oauth": false
      }
    }
  }
}
```

### Antigravity / Generic MCP

Add to your `mcp_config.json`:

```json
{
  "mcpServers": {
    "vibedeck": {
      "url": "http://localhost:3333/mcp/<PROJECT_ID>"
    }
  }
}
```

---

## Configuration & Custom SQLite Database Location

| Variable | Default | Description |
| :--- | :--- | :--- |
| `PORT` | `3333` | HTTP port for the REST API, MCP endpoint, SSE stream, and Web UI |
| `VIBEDECK_DB_PATH` | `~/.vibedeck/vibedeck.db` | SQLite database file path (`~` expands to your home directory) |

### Customizing the SQLite Database Location

By default, VibeDeck stores all projects and nodes at `~/.vibedeck/vibedeck.db` (`%USERPROFILE%\.vibedeck\vibedeck.db` on Windows). Leading `~` is automatically expanded across Windows, macOS, and Linux, parent directories are created automatically, and SQLite runs in WAL mode (creating sibling `*.db-wal` and `*.db-shm` files alongside the main `.db` file). Pass `:memory:` if you want an ephemeral in-memory database.

#### Method 1: `.env` File (Persistent Local Config)

Bun automatically loads `.env` at startup:

```bash
cp .env.example .env
```

Edit `.env` and set your preferred path (or `:memory:` for an ephemeral in-memory DB):

```dotenv
PORT=3333
VIBEDECK_DB_PATH=/path/to/your/vibedeck.db
# VIBEDECK_DB_PATH=:memory:
```

On Windows, forward slashes or escaped/normal Windows paths work (for example, `VIBEDECK_DB_PATH=D:/data/vibedeck.db`).

#### Method 2: Inline Environment Variable (Per-Run Override)

**macOS / Linux (bash / zsh):**

```bash
VIBEDECK_DB_PATH=/custom/path/vibedeck.db bun run start

# Or run with an ephemeral in-memory database (all data clears on exit)
VIBEDECK_DB_PATH=:memory: bun run start
```

**Windows (PowerShell):**

```powershell
$env:VIBEDECK_DB_PATH="D:\data\vibedeck.db"; bun run start

# Or run with an ephemeral in-memory database (all data clears on exit)
$env:VIBEDECK_DB_PATH=":memory:"; bun run start
```

#### Method 3: Docker Compose Volume Mount

In [docker-compose.yml](./docker-compose.yml), the container reads `/data/vibedeck.db`. Change the host side of the volume mount (`./data`) to any directory on your machine:

```yaml
    volumes:
      - /path/on/host:/data
```

---

## Built-in MCP Tools (Project-Scoped)

Every `/mcp/<PROJECT_ID>` endpoint exposes 6 tools scoped strictly to that project:

| Tool | Purpose |
| :--- | :--- |
| `get_project_tree` | Returns the project summary, groups, and hierarchical tree (supports `status_filter`) |
| `get_node_context` | Returns full node details plus inherited ancestor `scope_files`, `rules`, and `human_feedback` |
| `upsert_plan` | Creates or updates grouped hierarchical nodes inside a single SQLite transaction |
| `start_node` | Marks a node `in_progress` (with descendant cascade) and returns its full context + ancestor rules |
| `submit_for_review` | Saves `ai_report`, updates checklist items, and moves the node to `needs_review` |
| `add_revision` | Attaches a child `revision` node under an existing parent node |

---

## Development & Contributing

Run the backend and Vite frontend dev servers in separate terminals:

```bash
# Terminal 1: API + MCP + SSE server (http://localhost:3333)
bun run dev:server

# Terminal 2: Vite React dev server (proxies /api and /mcp -> :3333)
bun run dev:web
```

Run type-checking and tests:

```bash
bun x tsc --noEmit
bun test
```

See [CONTRIBUTING.md](./CONTRIBUTING.md) for contributor guidelines and [AGENTS.md](./AGENTS.md) for architectural invariants. Additional design docs live in [docs/PRD.md](./docs/PRD.md), [docs/SPEC.md](./docs/SPEC.md), and [docs/TECH_NOTES.md](./docs/TECH_NOTES.md).

---

## License

Licensed under the [MIT License](./LICENSE).
