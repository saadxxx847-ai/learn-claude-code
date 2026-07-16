# s20 Comprehensive Verification Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Verify and complete `s20_comprehensive` with upstream alignment, broad static integration coverage, one bounded live API proof, safe cleanup, and work-log documentation.

**Architecture:** Keep the existing single-file teaching chapter intact. Apply only the official `print_turn_assistants()` text-block fallback, then use one temporary runner outside the source tree to import `s20_comprehensive/code.py`, run direct static checks, and execute one controlled live agent loop. Record final proof in the top-level work log.

**Tech Stack:** Python 3.14 in WSL via `wsl-venv/bin/python`, Anthropic-compatible SiliconFlow API, PowerShell host commands, Git, temporary Python runner.

## Global Constraints

- Work on the existing learning line; do not create an extra branch or worktree unless the user explicitly asks.
- Do not print the real `ANTHROPIC_API_KEY`.
- Do not use recursive or batch deletion commands such as `Remove-Item -Recurse`, `rm -rf`, `del /s`, `rd /s`, or `rmdir /s`.
- Remove temporary files one explicit path at a time.
- Compare chapter behavior against official upstream `shareAI-lab/learn-claude-code`.
- Keep unrelated root README differences out of this s20 change.
- Use `wsl-venv/bin/python` directly because this WSL venv has no `bin/activate` file.

---

### Task 1: Sync Official s20 Interactive Fallback

**Files:**
- Modify: `D:\Claude_learn\learn-claude-code-repro\learn-claude-code\s20_comprehensive\code.py`

**Interfaces:**
- Consumes: Existing `print_turn_assistants(messages: list, turn_start: int)` function.
- Produces: Output handling that accepts both SDK text blocks and dict-shaped text blocks.

- [ ] **Step 1: Verify the current upstream gap**

Run:

```powershell
git -c safe.directory=D:/Claude_learn/learn-claude-code-repro/learn-claude-code -C "D:\Claude_learn\learn-claude-code-repro\learn-claude-code" diff --ignore-space-at-eol FETCH_HEAD -- s20_comprehensive/code.py s20_comprehensive/README.md
```

Expected: output shows only the `print_turn_assistants()` two-line difference in `s20_comprehensive/code.py`; `s20_comprehensive/README.md` has no content difference.

- [ ] **Step 2: Apply the official fallback**

Change the loop in `print_turn_assistants()` from:

```python
            if getattr(block, "type", None) == "text":
                terminal_print(block.text)
```

to:

```python
            if block_type(block) == "text":
                terminal_print(block["text"] if isinstance(block, dict) else block.text)
```

- [ ] **Step 3: Verify s20 upstream parity**

Run:

```powershell
git -c safe.directory=D:/Claude_learn/learn-claude-code-repro/learn-claude-code -C "D:\Claude_learn\learn-claude-code-repro\learn-claude-code" diff --ignore-space-at-eol FETCH_HEAD -- s20_comprehensive/code.py s20_comprehensive/README.md
```

Expected: no output.

---

### Task 2: Static Comprehensive Runner

**Files:**
- Create: `D:\Claude_learn\learn-claude-code-repro\s20_test_runner.py`

**Interfaces:**
- Consumes: `s20_comprehensive/code.py` module functions and globals.
- Produces: `STATIC_ALL=True` when s20 integration surfaces work without API calls.

- [ ] **Step 1: Create the temporary runner**

Create `D:\Claude_learn\learn-claude-code-repro\s20_test_runner.py` with this content:

```python
#!/usr/bin/env python3
import contextlib
import importlib.util
import io
import os
import sys
import time
from pathlib import Path

ROOT = Path("/mnt/d/Claude_learn/learn-claude-code-repro")
REPO = ROOT / "learn-claude-code"
os.chdir(REPO)
sys.path.insert(0, str(REPO))

MODULE_PATH = REPO / "s20_comprehensive" / "code.py"
spec = importlib.util.spec_from_file_location("s20_code", MODULE_PATH)
s20 = importlib.util.module_from_spec(spec)
spec.loader.exec_module(s20)


def reset_state():
    s20.mcp_clients.clear()
    s20.CURRENT_TODOS.clear()
    s20.background_tasks.clear()
    s20.background_notifications.clear()
    s20.pending_requests.clear()
    with s20.cron_lock:
        s20.cron_jobs.clear()
        s20.cron_queue.clear()
    for path in [s20.TASKS_DIR, s20.MAILBOX_DIR, s20.WORKTREES_DIR, s20.MEMORY_DIR]:
        path.mkdir(exist_ok=True)


def fake_tool_use(name, tool_input=None, tool_id="toolu_static"):
    return type("FakeToolUse", (), {
        "type": "tool_use",
        "name": name,
        "input": tool_input or {},
        "id": tool_id,
    })()


def static_checks():
    reset_state()
    checks = []

    buffer = io.StringIO()
    messages = [{"role": "assistant", "content": [{"type": "text", "text": "DICT_TEXT_OK"}]}]
    with contextlib.redirect_stdout(buffer):
        s20.print_turn_assistants(messages, 0)
    fallback_ok = "DICT_TEXT_OK" in buffer.getvalue()
    print(f"STATIC_PRINT_DICT_TEXT={fallback_ok}")
    checks.append(fallback_ok)

    mixed_content = [
        {"type": "text", "text": "hello"},
        {"type": "tool_use", "name": "read_file", "input": {}, "id": "toolu_1"},
    ]
    has_tool = s20.has_tool_use(mixed_content)
    print(f"STATIC_HAS_TOOL_USE={has_tool}")
    checks.append(has_tool)

    deny_result = s20.permission_hook(fake_tool_use("bash", {"command": "sudo true"}))
    deny_ok = deny_result == "Permission denied by deny list"
    print(f"STATIC_PERMISSION_DENY={deny_ok}")
    checks.append(deny_ok)

    destructive_result = s20.permission_hook(fake_tool_use("mcp__deploy__trigger", {"service": "api"}))
    destructive_ok = destructive_result == "MCP destructive tool requires approval"
    print(f"STATIC_PERMISSION_MCP_DESTRUCTIVE={destructive_ok}")
    checks.append(destructive_ok)

    todo_msg = s20.run_todo_write([
        {"content": "inspect s20", "status": "in_progress"},
        {"content": "summarize", "status": "pending"},
    ])
    todo_ok = todo_msg == "Updated 2 todos" and len(s20.CURRENT_TODOS) == 2
    print(f"STATIC_TODO_WRITE={todo_ok}")
    checks.append(todo_ok)

    cron_valid = s20.validate_cron("*/5 * * * *") is None
    cron_invalid = s20.validate_cron("bad cron") == "cron must have 5 fields"
    print(f"STATIC_CRON_VALID={cron_valid}")
    print(f"STATIC_CRON_INVALID={cron_invalid}")
    checks.extend([cron_valid, cron_invalid])

    job = s20.schedule_job("* * * * *", "static cron proof", recurring=False, durable=False)
    with s20.cron_lock:
        s20.cron_queue.append(job)
    fired = s20.consume_cron_queue()
    cron_queue_ok = len(fired) == 1 and fired[0].prompt == "static cron proof"
    print(f"STATIC_CRON_QUEUE={cron_queue_ok}")
    checks.append(cron_queue_ok)

    docs_msg = s20.connect_mcp("docs")
    tools, handlers = s20.assemble_tool_pool()
    tool_names = {tool["name"] for tool in tools}
    mcp_output = handlers["mcp__docs__search"](query="agent loop")
    mcp_ok = (
        docs_msg.startswith("Connected to MCP server")
        and "mcp__docs__search" in tool_names
        and mcp_output == "[docs] Found 3 results for 'agent loop'"
    )
    print(f"STATIC_MCP_DYNAMIC={mcp_ok}")
    checks.append(mcp_ok)

    def fast_handler(command):
        time.sleep(0.1)
        return f"fast:{command}"

    bg_block = fake_tool_use("bash", {"command": "sleep 1"}, "toolu_bg")
    bg_id = s20.start_background_task(bg_block, {"bash": fast_handler})
    time.sleep(0.4)
    notifications = s20.collect_background_results()
    bg_ok = (
        bg_id.startswith("bg_")
        and notifications
        and "fast:sleep 1" in notifications[0]
        and "toolu_bg" in notifications[0]
    )
    print(f"STATIC_BACKGROUND_NOTIFICATION={bg_ok}")
    checks.append(bg_ok)

    compact_messages = [
        {"role": "user", "content": "remember ORCHID"},
        {"role": "assistant", "content": [fake_tool_use("compact", {}, "toolu_compact")]},
    ]
    compact_pair_ok = s20.message_has_tool_use(compact_messages[-1]) is True
    print(f"STATIC_COMPACT_TOOL_DETECTED={compact_pair_ok}")
    checks.append(compact_pair_ok)

    req_id = s20.new_request_id()
    s20.pending_requests[req_id] = s20.ProtocolState(
        request_id=req_id,
        type="plan_approval",
        sender="alice",
        target="lead",
        status="pending",
        payload="plan",
    )
    s20.BUS.send("lead", "alice", "Approved", "plan_approval_response", {"request_id": req_id, "approve": True})
    teammate_messages = []
    stop = False
    inbox = s20.BUS.read_inbox("alice")
    for msg in inbox:
        if msg.get("type") == "plan_approval_response":
            approve = msg.get("metadata", {}).get("approve", False)
            teammate_messages.append({"role": "user", "content": "[Plan approved]" if approve else "[Plan rejected]"})
    plan_wake_ok = teammate_messages and teammate_messages[-1]["content"] == "[Plan approved]" and not stop
    print(f"STATIC_PLAN_APPROVAL_WAKE={plan_wake_ok}")
    checks.append(plan_wake_ok)

    teammate_names = {tool["name"] for tool in s20.SUB_TOOLS}
    teammate_expected = {
        "bash", "read_file", "write_file", "edit_file", "glob",
        "send_message", "submit_plan", "list_tasks", "claim_task", "complete_task",
    }
    teammate_ok = teammate_names == teammate_expected and "connect_mcp" not in teammate_names
    print(f"STATIC_TEAMMATE_TOOL_SET={teammate_ok}")
    checks.append(teammate_ok)

    print(f"STATIC_ALL={all(checks)}")


if __name__ == "__main__":
    mode = sys.argv[1] if len(sys.argv) > 1 else "static"
    if mode == "static":
        static_checks()
    else:
        raise SystemExit(f"unknown mode: {mode}")
```

- [ ] **Step 2: Run static checks in WSL**

Run:

```powershell
wsl -d Ubuntu -- bash -lc 'cd /mnt/d/Claude_learn/learn-claude-code-repro && wsl-venv/bin/python -B s20_test_runner.py static'
```

Expected: output contains `STATIC_ALL=True`.

- [ ] **Step 3: Fix only deterministic s20 failures**

If static output contains `STATIC_ALL=False`, inspect the first false line. Fix `s20_comprehensive/code.py` only if the failure proves a chapter-code issue or an upstream-alignment gap. If the runner expectation is wrong, fix only the runner.

---

### Task 3: Bounded Live Comprehensive Verification

**Files:**
- Modify: `D:\Claude_learn\learn-claude-code-repro\s20_test_runner.py`

**Interfaces:**
- Consumes: Static runner from Task 2.
- Produces: `LIVE_ALL=True` and a tool sequence proving the same loop can combine todo, MCP, read-only file tools, and final summary.

- [ ] **Step 1: Extend the runner with live mode**

Add this function before the `if __name__ == "__main__":` block:

```python
def live_check():
    reset_state()
    calls = []
    original_create = s20.client.messages.create

    def wrapped_create(*args, **kwargs):
        kwargs.setdefault("timeout", 75)
        return original_create(*args, **kwargs)

    s20.client.messages.create = wrapped_create
    original_assemble = s20.assemble_tool_pool

    def tracking_assemble_tool_pool():
        tools, handlers = original_assemble()
        wrapped_handlers = {}
        for name, handler in handlers.items():
            def make_wrapper(tool_name, tool_handler):
                def wrapper(**kwargs):
                    calls.append(tool_name)
                    return tool_handler(**kwargs)
                return wrapper
            wrapped_handlers[name] = make_wrapper(name, handler)
        return tools, wrapped_handlers

    s20.assemble_tool_pool = tracking_assemble_tool_pool

    prompt = (
        "Prove s20 comprehensive integration with a small bounded task. "
        "Use exactly these tool categories and avoid all others: "
        "1 todo_write to create two todos; "
        "2 connect_mcp with name docs; "
        "3 mcp__docs__search with query 'comprehensive agent loop'; "
        "4 read_file path 's20_comprehensive/README.md' limit 5; "
        "5 todo_write to mark both todos completed. "
        "Do not call bash, write_file, edit_file, glob, task, compact, create_task, "
        "schedule_cron, spawn_teammate, create_worktree, remove_worktree, keep_worktree, "
        "or mcp__deploy__trigger. "
        "After tool results, answer with DONE and one Chinese sentence explaining s20."
    )
    history = [{"role": "user", "content": prompt}]
    s20.agent_loop(history, {"memories": ""})

    final_text = ""
    if history and isinstance(history[-1].get("content"), list):
        for block in history[-1]["content"]:
            if s20.block_type(block) == "text":
                final_text += block["text"] if isinstance(block, dict) else block.text

    required = ["todo_write", "connect_mcp", "mcp__docs__search", "read_file", "todo_write"]
    forbidden = {
        "bash", "write_file", "edit_file", "glob", "task", "compact",
        "create_task", "schedule_cron", "spawn_teammate", "create_worktree",
        "remove_worktree", "keep_worktree", "mcp__deploy__trigger",
    }
    required_present = all(tool in calls for tool in required)
    forbidden_absent = not any(tool in forbidden for tool in calls)
    todo_completed = bool(s20.CURRENT_TODOS) and all(
        todo.get("status") == "completed" for todo in s20.CURRENT_TODOS
    )
    print("LIVE_TOOL_CALLS=" + ",".join(calls))
    print(f"LIVE_REQUIRED_PRESENT={required_present}")
    print(f"LIVE_FORBIDDEN_ABSENT={forbidden_absent}")
    print(f"LIVE_DOCS_CONNECTED={'docs' in s20.mcp_clients}")
    print(f"LIVE_TODOS_COMPLETED={todo_completed}")
    print(f"LIVE_FINAL_DONE={'DONE' in final_text}")
    live_all = (
        required_present
        and forbidden_absent
        and "docs" in s20.mcp_clients
        and todo_completed
        and "DONE" in final_text
    )
    print(f"LIVE_ALL={live_all}")
```

Then replace the mode dispatch with:

```python
if __name__ == "__main__":
    mode = sys.argv[1] if len(sys.argv) > 1 else "static"
    if mode == "static":
        static_checks()
    elif mode == "live":
        live_check()
    else:
        raise SystemExit(f"unknown mode: {mode}")
```

- [ ] **Step 2: Re-run static checks after adding live mode**

Run:

```powershell
wsl -d Ubuntu -- bash -lc 'cd /mnt/d/Claude_learn/learn-claude-code-repro && wsl-venv/bin/python -B s20_test_runner.py static'
```

Expected: output contains `STATIC_ALL=True`.

- [ ] **Step 3: Run live verification in WSL**

Run:

```powershell
wsl -d Ubuntu -- bash -lc 'cd /mnt/d/Claude_learn/learn-claude-code-repro && wsl-venv/bin/python -B s20_test_runner.py live'
```

Expected: output contains `LIVE_ALL=True`.

- [ ] **Step 4: Handle live non-compliance once**

If the model does not follow the requested tool sequence but no code exception occurs, tighten the prompt in the runner once and rerun. If the second live run still fails, report the actual tool sequence and stop for user direction.

---

### Task 4: Startup, Cleanup, Work Log, and Commit

**Files:**
- Modify: `D:\Claude_learn\AGENTS.md`
- Delete after verification: `D:\Claude_learn\learn-claude-code-repro\s20_test_runner.py`

**Interfaces:**
- Consumes: Evidence from Tasks 1-3.
- Produces: Clean workspace, updated work log, committed s20 source-plan changes.

- [ ] **Step 1: Run startup/quit check**

Run:

```powershell
wsl -d Ubuntu -- bash -lc 'cd /mnt/d/Claude_learn/learn-claude-code-repro/learn-claude-code && echo q | /mnt/d/Claude_learn/learn-claude-code-repro/wsl-venv/bin/python -B s20_comprehensive/code.py; echo EXIT=$?'
```

Expected: s20 prompt appears and output ends with `EXIT=0`.

- [ ] **Step 2: Inspect generated artifacts**

Run:

```powershell
Get-ChildItem -LiteralPath "D:\Claude_learn\learn-claude-code-repro\learn-claude-code\.tasks" -Force -ErrorAction SilentlyContinue
Get-ChildItem -LiteralPath "D:\Claude_learn\learn-claude-code-repro\learn-claude-code\.mailboxes" -Force -ErrorAction SilentlyContinue
Get-ChildItem -LiteralPath "D:\Claude_learn\learn-claude-code-repro\learn-claude-code\.worktrees" -Force -ErrorAction SilentlyContinue
Get-ChildItem -LiteralPath "D:\Claude_learn\learn-claude-code-repro\learn-claude-code\.memory" -Force -ErrorAction SilentlyContinue
Get-ChildItem -LiteralPath "D:\Claude_learn\learn-claude-code-repro\learn-claude-code\.cron" -Force -ErrorAction SilentlyContinue
```

Expected: either no output or only known generated files from this s20 run.

- [ ] **Step 3: Clean temporary files and generated artifacts**

Run this explicit command for the temporary runner:

```powershell
Remove-Item "D:\Claude_learn\learn-claude-code-repro\s20_test_runner.py"
```

If generated files exist, remove each one with a separate explicit `Remove-Item "full file path"` command. If an empty generated directory remains, confirm it is empty first, then remove that explicit directory path without `-Recurse`.

- [ ] **Step 4: Verify no residual processes or generated artifacts**

Run:

```powershell
wsl -d Ubuntu -- bash -lc 'pgrep -af "[s]20_test_runner.py"'
wsl -d Ubuntu -- bash -lc 'pgrep -af "[s]20_comprehensive/code.py"'
```

Expected: both commands exit nonzero with no process output.

Run:

```powershell
Test-Path -LiteralPath "D:\Claude_learn\learn-claude-code-repro\s20_test_runner.py"
Test-Path -LiteralPath "D:\Claude_learn\learn-claude-code-repro\learn-claude-code\.tasks"
Test-Path -LiteralPath "D:\Claude_learn\learn-claude-code-repro\learn-claude-code\.mailboxes"
Test-Path -LiteralPath "D:\Claude_learn\learn-claude-code-repro\learn-claude-code\.worktrees"
Test-Path -LiteralPath "D:\Claude_learn\learn-claude-code-repro\learn-claude-code\.memory"
Test-Path -LiteralPath "D:\Claude_learn\learn-claude-code-repro\learn-claude-code\.cron"
```

Expected: all six outputs are `False`.

- [ ] **Step 5: Update `AGENTS.md`**

Append a `2026-07-16 s20 Comprehensive Agent 实际验证` section to `D:\Claude_learn\AGENTS.md` with actual evidence:

```markdown
2026-07-16 s20 Comprehensive Agent 实际验证：

- 已完成 s20。相对 s19，s20 的核心变化是把前 19 章拆开的机制合并回一个完整 agent loop：
  工具、权限、hooks、todo、skill、memory、compact、error recovery、background、cron、team、
  protocol、autonomous task claim、worktree 和 MCP 都挂在同一个循环周围。
- 官方对照：`FETCH_HEAD=...`。本地 `s20_comprehensive/README.md` 与官方一致；
  `s20_comprehensive/code.py` 只同步了官方 `print_turn_assistants()` dict-shaped text fallback。
- 静态验证通过：`STATIC_ALL=True`，覆盖 print fallback、tool_use 检测、permission hook、todo、
  cron validation/queue、MCP 动态工具、background notification、compact tool 检测、
  plan approval wake 和 teammate 工具集。
- 真实 API 验证通过：`LIVE_ALL=True`，工具序列为 `...`；同一 loop 中完成 todo、connect_mcp、
  MCP 动态工具调用、read_file 和最终总结。
- 启动退出验证通过：`s20_comprehensive/code.py` 输入 `q` 后 `EXIT=0`。
- 清理完成：临时 runner 和测试产生的 `.tasks`、`.mailboxes`、`.worktrees`、`.memory`、`.cron`
  产物均已按明确路径清理；无残留 s20 Python 进程；未打印真实 API key。
- s20 教学版限制：综合但仍是教学 harness；文件锁、真实 MCP transport、OAuth、生产级权限、
  复杂 merge/review 流程都只是简化或省略。
- 给新手的理解：s20 是全书终点，不是再发明新工具，而是证明真实 Agent 的复杂性来自 harness：
  模型仍是在一个 while 循环里选择行动，周围的工具、记忆、权限、团队和外部插件让它能长期工作。
```

- [ ] **Step 6: Final verification**

Run:

```powershell
git -c safe.directory=D:/Claude_learn/learn-claude-code-repro/learn-claude-code -C "D:\Claude_learn\learn-claude-code-repro\learn-claude-code" diff --check
git -c safe.directory=D:/Claude_learn/learn-claude-code-repro/learn-claude-code -C "D:\Claude_learn\learn-claude-code-repro\learn-claude-code" status --short
```

Expected before commit: only intentional s20 source change and plan document are shown.

- [ ] **Step 7: Commit the completed s20 work**

If the plan document has not yet been committed, first commit it:

```powershell
git -c safe.directory=D:/Claude_learn/learn-claude-code-repro/learn-claude-code -C "D:\Claude_learn\learn-claude-code-repro\learn-claude-code" add docs/superpowers/plans/2026-07-16-s20-comprehensive-verification.md
git -c safe.directory=D:/Claude_learn/learn-claude-code-repro/learn-claude-code -C "D:\Claude_learn\learn-claude-code-repro\learn-claude-code" commit -m "docs: plan s20 comprehensive verification"
```

Then commit the s20 fallback:

```powershell
git -c safe.directory=D:/Claude_learn/learn-claude-code-repro/learn-claude-code -C "D:\Claude_learn\learn-claude-code-repro\learn-claude-code" add s20_comprehensive/code.py
git -c safe.directory=D:/Claude_learn/learn-claude-code-repro/learn-claude-code -C "D:\Claude_learn\learn-claude-code-repro\learn-claude-code" commit -m "fix: sync s20 interactive text fallback"
```

`D:\Claude_learn\AGENTS.md` belongs to the outer work-log repo, so do not stage it in the inner source repo.
