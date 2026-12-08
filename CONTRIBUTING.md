# Contributing to VibeDeck

Thank you for your interest in contributing to VibeDeck!

## Prerequisites

- [Bun](https://bun.sh) `v1.4.0` or later

## Local Development Setup

```bash
git clone https://github.com/khmalz/vibedeck.git
cd vibedeck
bun install
```

Run the backend and frontend dev servers in separate terminals:

```bash
# Terminal 1: Hono API, MCP, and SSE server (http://localhost:3333)
bun run dev:server

# Terminal 2: Vite React dev server (proxies /api and /mcp -> :3333)
bun run dev:web
```

## Verification

Before opening a pull request, make sure type-checking, build, and tests pass:

```bash
bun x tsc --noEmit
bun run build
bun test
```

## Architecture & Scope Invariants

Please review [AGENTS.md](./AGENTS.md) and [docs/PRD.md](./docs/PRD.md) before making changes. Key invariants:

- **Runtime:** Bun only (`bun`, `bun:sqlite`, `@hono/bun`, `bun:test`).
- **Strict Project Isolation:** All MCP tools and SQL queries must stay scoped by `project_id`; never expose cross-project listing tools or auto-create projects from `/mcp/:projectId`.
- **MCP Transport:** Instantiate a fresh `McpServer` and stateless `WebStandardStreamableHTTPServerTransport` per request, return concise Markdown, and broadcast `project_updated` via SSE after mutating transactions commit.
- **Inspector Ownership Boundaries:** `ai_report` is permanently read-only; shared spec fields stay behind the explicit **Edit** toggle; human review actions remain always active.
- **v0.1 Scope:** Keep changes within local-first command deck scope (no auth/cloud, no in-app LLM calls, no direct target-repo file or Git mutations).

## Pull Request Checklist

1. Keep PRs focused and concise.
2. Add or update unit/integration tests in `server/` for backend or MCP behavior changes.
3. Verify `bun x tsc --noEmit`, `bun run build`, and `bun test` all pass.
