# s20 Comprehensive Verification Design

Date: 2026-07-16
Chapter: `s20_comprehensive`
Mode: Inline execution on the existing learning line

## Goal

Complete `s20_comprehensive` by verifying that the final chapter really combines the previous mechanisms into one working harness loop. The verification should keep the chapter aligned with official upstream, prove the key integration points with mostly static checks plus one bounded live API run, clean temporary artifacts safely, and record the result in `D:\Claude_learn\AGENTS.md`.

## Scope

This verification covers:

- Upstream comparison for `s20_comprehensive`.
- The small official interactive-output fallback difference in `s20_comprehensive/code.py`.
- Static checks for the main integration points:
  - tool-use detection by actual content rather than only `stop_reason`;
  - hook and permission behavior;
  - todo reminder state;
  - compact tool message pairing;
  - prompt-too-long and retry recovery surfaces;
  - background task start response and notification collection;
  - cron validation and queue behavior;
  - MCP dynamic tool discovery;
  - teammate plan-approval gate;
  - worktree-bound teammate file-tool cwd behavior by code inspection and small direct calls.
- One bounded live API run proving that the single s20 loop can use multiple integrated mechanisms in the same session.
- Startup/quit verification.
- Cleanup of temporary runners and generated `.tasks`, `.mailboxes`, `.worktrees`, `.memory`, `.cron`, transcript, or tool-result artifacts by explicit path only.
- Final beginner-friendly Chinese explanation and work-log update.

This verification does not cover:

- Re-running every heavy live scenario from s01-s19.
- Running a full multi-teammate worktree race test again.
- Triggering a real destructive MCP deploy action.
- Waiting real minutes for cron jobs when direct queue/static validation can prove the scheduler path.
- Implementing real MCP transports, OAuth, or production-grade permissions beyond the teaching mock.
- Updating unrelated root README differences.

## Current Context

The latest completed chapter is `s19_mcp_plugin`. The inner source repository is clean before starting s20. Official upstream `main` was refreshed into `FETCH_HEAD`.

Local `s20_comprehensive/README.md` matches upstream. Local `s20_comprehensive/code.py` differs from upstream only in `print_turn_assistants()`: the official version handles both SDK text blocks and dict-shaped text blocks through `block_type(block)`, while local code only handles SDK objects through `getattr(block, "type", None)`. This is the same category of interactive text fallback already synchronized for s18 and s19, and should be applied here.

## Recommended Approach

Use the balanced verification path:

1. Sync the official `print_turn_assistants()` fallback in `s20_comprehensive/code.py`.
2. Write one temporary runner under `D:\Claude_learn\learn-claude-code-repro\`.
3. Use the runner for static and direct-call checks that do not spend API:
   - verify official fallback now prints dict-shaped text blocks;
   - verify `has_tool_use()` finds real tool-use blocks in mixed content;
   - verify `connect_mcp("docs")` and `assemble_tool_pool()` expose `mcp__docs__search`;
   - verify permission hook blocks deny-listed commands and flags destructive MCP tools;
   - verify cron validation accepts a normal five-field cron and rejects malformed cron;
   - verify `start_background_task()` returns a bounded start response and `collect_background_results()` injects a task notification;
   - verify compact handling keeps assistant/tool-result pairing valid when the model asks for `compact`;
   - verify plan-approval response handling appends a user message that wakes a teammate back into work;
   - verify teammate tool definitions remain the intended limited set.
4. Use a bounded live API test that proves integration without becoming a stress test:
   - prompt the Lead to create a short todo list;
   - connect the docs MCP server;
   - call `mcp__docs__search`;
   - read the first few lines of `s20_comprehensive/README.md`;
   - update todo state and summarize with `DONE`.
   This proves the same loop can combine todo, dynamic MCP tools, regular file tools, hooks, tool results, and final text. It avoids teammate/worktree/cron/background live complexity because those are covered statically or by prior chapters.
5. Run startup/quit check using `echo q`.
6. Clean all temporary files and generated directories one explicit path at a time.
7. Record evidence and explanation in `D:\Claude_learn\AGENTS.md`.

## Validation Evidence

The final report should include:

- Upstream parity result and the intentional s20 fallback sync.
- Static check summary with `STATIC_ALL=True`.
- Live check summary with `LIVE_ALL=True`, including the tool-call sequence.
- Startup check result with `EXIT=0`.
- Cleanup confirmation showing no temporary runner, no residual s20 process, and no generated artifacts left by the test.
- Git working-tree summary after cleanup.

## Error Handling

If a static check fails, first identify whether the runner expectation is wrong or the chapter code path is actually broken. Fix chapter code only when a deterministic failure proves a real s20 defect or an upstream-alignment gap.

If the live model does not follow the requested sequence, inspect the actual tool calls. If the wrong behavior is model non-compliance rather than code failure, tighten the prompt and rerun once. If a second bounded live run still fails, stop and report the actual sequence instead of spending more API.

If WSL commands fail with `WSL_E_DISTRO_NOT_FOUND`, rerun with approved elevated permissions as in earlier chapters. Use `wsl-venv/bin/python` directly because this environment's WSL venv has no `bin/activate` script.

## Cleanup Rules

Follow `D:\Claude_learn\AGENTS.md`: no recursive delete and no batch delete. Remove only one explicit file path at a time. Remove empty generated directories only after confirming they are empty.

## Beginner Explanation Target

After completion, explain in Chinese:

- What s20 is for: it is the final combined harness where the mechanisms from s01-s19 live around one agent loop.
- What changed from s19: s19 only added MCP to a mostly narrow chapter; s20 keeps MCP and restores the rest of the system around it.
- Why it matters: a real coding agent is not one trick, but a loop surrounded by tools, permissions, memory, compression, recovery, background work, team coordination, worktree isolation, and external plugins.
