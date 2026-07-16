# s19 MCP Plugin Verification Design

Date: 2026-07-16
Chapter: `s19_mcp_plugin`
Mode: Inline execution on the existing learning line

## Goal

Complete `s19_mcp_plugin` by verifying that the chapter faithfully demonstrates MCP-style external tool discovery and invocation. The work should keep the local chapter aligned with the official upstream chapter, prove the new MCP mechanism with static and live checks, clean up temporary artifacts safely, and record the result in `D:\Claude_learn\AGENTS.md`.

## Scope

This verification covers:

- Upstream comparison for `s19_mcp_plugin`.
- The small official interactive-output fallback difference in `s19_mcp_plugin/code.py`.
- Static checks for `MCPClient`, `connect_mcp`, `normalize_mcp_name`, `assemble_tool_pool`, mock server discovery, namespaced tool names, and Lead-only MCP availability.
- A bounded live API run where the Lead connects `docs` and `deploy`, then calls MCP-discovered tools.
- Startup/quit verification.
- Cleanup of temporary runners and generated `.tasks`, `.mailboxes`, `.worktrees`, or `.memory` artifacts by explicit path only.
- Final beginner-friendly Chinese explanation and work-log update.

This verification does not cover:

- Real stdio, HTTP, SSE, WebSocket, OAuth, or channel-notification MCP transports.
- Giving MCP tools to teammate agents.
- Re-running heavy s18 worktree or multi-teammate proofs.
- Updating the unrelated root README Kode link difference.

## Current Context

The latest completed chapter is `s18_worktree_isolation`. The inner repository is clean before starting s19. Official upstream `main` was fetched into `FETCH_HEAD` at commit `a9cafe953aa714f9cb1171f217d96bd2734bbcc7`.

Local `s19_mcp_plugin/README.md` matches upstream. Local `s19_mcp_plugin/code.py` differs from upstream only by a two-line fallback in the interactive print loop for dict-shaped text blocks. This is the same category of compatibility fallback that was synchronized for s18, and should be applied here.

## Approach

Use the medium-confidence, bounded path:

1. Sync the two-line official fallback in `s19_mcp_plugin/code.py`.
2. Write one temporary runner under `D:\Claude_learn\learn-claude-code-repro\`.
3. Use the runner for no-API static checks:
   - `connect_mcp("docs")` discovers `search` and `get_version`.
   - `connect_mcp("deploy")` discovers `trigger` and `status`.
   - Repeated and unknown server connections return controlled messages.
   - `normalize_mcp_name()` replaces disallowed characters with `_`.
   - `assemble_tool_pool()` adds `mcp__docs__search`, `mcp__docs__get_version`, `mcp__deploy__trigger`, and `mcp__deploy__status`.
   - MCP tool handlers call the original mock server handlers.
   - MCP descriptions preserve `(readOnly)` and `(destructive)` annotations.
   - Teammate tools remain the fixed eight-tool subset and do not include MCP tools.
   - Dynamic rebuild after `connect_mcp` makes newly discovered tools available.
4. Use the same runner for one bounded live API test:
   - Prompt the Lead to connect `docs`, call `mcp__docs__search`, connect `deploy`, call `mcp__deploy__status`, and summarize.
   - Avoid `mcp__deploy__trigger` in the live test because it is labeled destructive, even though this teaching mock only returns text.
   - Set request timeouts in the runner so the run cannot wait indefinitely.
5. Run startup/quit check for `python s19_mcp_plugin/code.py`.
6. Clean all temporary files and generated directories one explicit path at a time.
7. Record evidence and explanation in `D:\Claude_learn\AGENTS.md`.

## Validation Evidence

The final report should include:

- Upstream parity result and any intentional local change.
- Static check summary with `STATIC_ALL=True`.
- Live check summary with `LIVE_ALL=True`, including the MCP tool call sequence.
- Startup check result with `EXIT=0`.
- Cleanup confirmation showing no temporary runner, no residual s19 process, and no `.tasks`, `.mailboxes`, `.worktrees`, or `.memory` artifacts left by the test.
- Git working-tree summary after cleanup.

## Error Handling

If the live model does not call the requested MCP tools, first inspect the tool-call sequence and prompt wording. If the failure is a transient model compliance issue rather than a code failure, tighten the prompt and rerun once with the same bounded structure. If the code path fails deterministically, stop and debug the smallest failing static case before trying the live run again.

If Git operations are blocked by Windows safe-directory checks, use per-command `-c safe.directory=...` rather than changing global Git configuration. If network fetch is unavailable, rely on already fetched `FETCH_HEAD` and the official raw file comparison collected during design.

## Cleanup Rules

Follow `D:\Claude_learn\AGENTS.md`: no recursive delete and no batch delete. Remove only one explicit file path at a time. Remove empty generated directories only after confirming they are empty.

## Beginner Explanation Target

After completion, explain in Chinese:

- What s19 is for: letting the Agent connect external tools through a standard protocol instead of hand-writing every tool.
- What changed from s18: s18 isolates where teammates work; s19 expands what the Lead can call by dynamically discovering MCP tools.
- Why it matters: future tools can come from external servers with namespaced tool names such as `mcp__docs__search`, reducing custom glue code and avoiding name collisions.
