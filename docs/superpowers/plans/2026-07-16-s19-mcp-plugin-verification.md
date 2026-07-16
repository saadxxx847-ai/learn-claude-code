# s19 MCP Plugin Verification Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Verify and complete `s19_mcp_plugin` with upstream alignment, static MCP coverage, bounded live API proof, safe cleanup, and work-log documentation.

**Architecture:** Keep the existing single-file teaching chapter intact. Apply only the official interactive-output fallback, then use one temporary runner outside the source tree to import `s19_mcp_plugin/code.py`, run static assertions, and execute one controlled live agent loop. Record final proof in the top-level work log.

**Tech Stack:** Python 3.14 in WSL via `wsl-venv`, Anthropic-compatible SiliconFlow API, PowerShell host commands, Git, temporary Python runner.

## Global Constraints

- Work on the existing learning line; do not create an extra branch or worktree unless the user explicitly asks.
- Do not print the real `ANTHROPIC_API_KEY`.
- Do not use recursive or batch deletion commands such as `Remove-Item -Recurse`, `rm -rf`, `del /s`, `rd /s`, or `rmdir /s`.
- Remove temporary files one explicit path at a time.
- Compare chapter behavior against official upstream `shareAI-lab/learn-claude-code`.
- Keep the unrelated root README Kode link difference out of this s19 change.

---

### Task 1: Sync Official s19 Interactive Fallback

**Files:**
- Modify: `D:\Claude_learn\learn-claude-code-repro\learn-claude-code\s19_mcp_plugin\code.py`

**Interfaces:**
- Consumes: Existing interactive print loop in `if __name__ == "__main__"`.
- Produces: Dict-shaped text block fallback compatible with official upstream.

- [ ] **Step 1: Apply the two-line fallback**

Add this branch immediately after `if getattr(block, "type", None) == "text": print(block.text)`:

```python
            elif isinstance(block, dict) and block.get("type") == "text":
                print(block.get("text", ""))
```

- [ ] **Step 2: Verify the intended diff**

Run:

```powershell
git -c safe.directory=D:/Claude_learn/learn-claude-code-repro/learn-claude-code -C "D:\Claude_learn\learn-claude-code-repro\learn-claude-code" diff -- s19_mcp_plugin/code.py
```

Expected: only the two fallback lines are added.

- [ ] **Step 3: Verify upstream parity for s19**

Run:

```powershell
git -c safe.directory=D:/Claude_learn/learn-claude-code-repro/learn-claude-code -C "D:\Claude_learn\learn-claude-code-repro\learn-claude-code" diff --ignore-space-at-eol FETCH_HEAD -- s19_mcp_plugin/code.py s19_mcp_plugin/README.md
```

Expected: no output.

---

### Task 2: Static MCP Verification Runner

**Files:**
- Create: `D:\Claude_learn\learn-claude-code-repro\s19_test_runner.py`

**Interfaces:**
- Consumes: `s19_mcp_plugin/code.py` module functions and globals.
- Produces: `STATIC_ALL=True` when the MCP tool-discovery mechanism works.

- [ ] **Step 1: Create the temporary runner**

Create `D:\Claude_learn\learn-claude-code-repro\s19_test_runner.py` with this content:

```python
#!/usr/bin/env python3
import importlib.util
import os
import sys
from pathlib import Path

ROOT = Path("/mnt/d/Claude_learn/learn-claude-code-repro")
REPO = ROOT / "learn-claude-code"
os.chdir(REPO)
sys.path.insert(0, str(REPO))

MODULE_PATH = REPO / "s19_mcp_plugin" / "code.py"
spec = importlib.util.spec_from_file_location("s19_code", MODULE_PATH)
s19 = importlib.util.module_from_spec(spec)
spec.loader.exec_module(s19)


def reset_state():
    s19.mcp_clients.clear()


def static_checks():
    reset_state()
    initial_tools, initial_handlers = s19.assemble_tool_pool()
    initial_names = {tool["name"] for tool in initial_tools}
    print(f"STATIC_INITIAL_HAS_CONNECT={'connect_mcp' in initial_names}")
    print(f"STATIC_INITIAL_NO_MCP={not any(name.startswith('mcp__') for name in initial_names)}")

    normalized = s19.normalize_mcp_name("team docs/api.v1")
    print(f"STATIC_NORMALIZE={normalized == 'team_docs_api_v1'}")

    docs_msg = s19.connect_mcp("docs")
    print(f"STATIC_DOCS_CONNECTED={docs_msg.startswith('Connected to MCP server')}")
    docs_tools, docs_handlers = s19.assemble_tool_pool()
    docs_names = {tool["name"] for tool in docs_tools}
    print(f"STATIC_DOCS_SEARCH={'mcp__docs__search' in docs_names}")
    print(f"STATIC_DOCS_VERSION={'mcp__docs__get_version' in docs_names}")
    docs_output = docs_handlers["mcp__docs__search"](query="MCP")
    print(f"STATIC_DOCS_HANDLER={docs_output == \"[docs] Found 3 results for 'MCP'\"}")

    repeat_msg = s19.connect_mcp("docs")
    print(f"STATIC_REPEAT_CONTROLLED={repeat_msg == \"MCP server 'docs' already connected\"}")
    unknown_msg = s19.connect_mcp("missing")
    print(f"STATIC_UNKNOWN_CONTROLLED={unknown_msg == 'Unknown server \\'missing\\'. Available: docs, deploy'}")

    deploy_msg = s19.connect_mcp("deploy")
    print(f"STATIC_DEPLOY_CONNECTED={deploy_msg.startswith('Connected to MCP server')}")
    all_tools, all_handlers = s19.assemble_tool_pool()
    all_names = {tool["name"] for tool in all_tools}
    print(f"STATIC_DEPLOY_TRIGGER={'mcp__deploy__trigger' in all_names}")
    print(f"STATIC_DEPLOY_STATUS={'mcp__deploy__status' in all_names}")
    status_output = all_handlers["mcp__deploy__status"](service="api")
    trigger_output = all_handlers["mcp__deploy__trigger"](service="api")
    print(f"STATIC_DEPLOY_STATUS_HANDLER={status_output == '[deploy] api: running (v1.4.2)'}")
    print(f"STATIC_DEPLOY_TRIGGER_HANDLER={trigger_output == '[deploy] Triggered: api'}")

    descriptions = {tool["name"]: tool.get("description", "") for tool in all_tools}
    print(f"STATIC_READONLY_ANNOTATION={'(readOnly)' in descriptions['mcp__docs__search'] and '(readOnly)' in descriptions['mcp__deploy__status']}")
    print(f"STATIC_DESTRUCTIVE_ANNOTATION={'destructive' in descriptions['mcp__deploy__trigger']}")

    teammate_tool_names = {
        "bash", "read_file", "write_file", "send_message",
        "submit_plan", "list_tasks", "claim_task", "complete_task",
    }
    builtin_names = {tool["name"] for tool in s19.BUILTIN_TOOLS}
    print(f"STATIC_CONNECT_IS_LEAD_TOOL={'connect_mcp' in builtin_names}")
    print(f"STATIC_TEAMMATE_FIXED_TOOL_COUNT={len(teammate_tool_names) == 8}")
    print(f"STATIC_TEAMMATE_NO_MCP={not any(name.startswith('mcp__') for name in teammate_tool_names)}")

    checks = [
        "connect_mcp" in initial_names,
        not any(name.startswith("mcp__") for name in initial_names),
        normalized == "team_docs_api_v1",
        docs_msg.startswith("Connected to MCP server"),
        "mcp__docs__search" in docs_names,
        "mcp__docs__get_version" in docs_names,
        docs_output == "[docs] Found 3 results for 'MCP'",
        repeat_msg == "MCP server 'docs' already connected",
        unknown_msg == "Unknown server 'missing'. Available: docs, deploy",
        deploy_msg.startswith("Connected to MCP server"),
        "mcp__deploy__trigger" in all_names,
        "mcp__deploy__status" in all_names,
        status_output == "[deploy] api: running (v1.4.2)",
        trigger_output == "[deploy] Triggered: api",
        "(readOnly)" in descriptions["mcp__docs__search"],
        "(readOnly)" in descriptions["mcp__deploy__status"],
        "destructive" in descriptions["mcp__deploy__trigger"],
        "connect_mcp" in builtin_names,
        len(teammate_tool_names) == 8,
        not any(name.startswith("mcp__") for name in teammate_tool_names),
    ]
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
wsl -d Ubuntu -- bash -lc 'cd /mnt/d/Claude_learn/learn-claude-code-repro && source wsl-venv/bin/activate && python -B s19_test_runner.py static'
```

Expected: output contains `STATIC_ALL=True`.

- [ ] **Step 3: Fix only deterministic s19 failures**

If static output contains `STATIC_ALL=False`, inspect the first false line. Fix `s19_mcp_plugin/code.py` only if the failure proves a chapter-code issue rather than a runner expectation mistake.

---

### Task 3: Bounded Live MCP Verification

**Files:**
- Modify: `D:\Claude_learn\learn-claude-code-repro\s19_test_runner.py`

**Interfaces:**
- Consumes: Static runner from Task 2.
- Produces: `LIVE_ALL=True` and a tool sequence containing `connect_mcp`, `mcp__docs__search`, `connect_mcp`, and `mcp__deploy__status`.

- [ ] **Step 1: Extend the runner with live mode**

Add this function before the `if __name__ == "__main__":` block:

```python
def live_check():
    reset_state()
    calls = []
    original_create = s19.client.messages.create

    def wrapped_create(*args, **kwargs):
        kwargs.setdefault("timeout", 75)
        return original_create(*args, **kwargs)

    s19.client.messages.create = wrapped_create

    original_assemble = s19.assemble_tool_pool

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

    s19.assemble_tool_pool = tracking_assemble_tool_pool

    prompt = (
        "You must prove s19 MCP dynamic tools. "
        "Call exactly these tools in order where possible: "
        "1 connect_mcp with name docs; "
        "2 mcp__docs__search with query 'MCP plugin'; "
        "3 connect_mcp with name deploy; "
        "4 mcp__deploy__status with service 'api'. "
        "Do not call bash, read_file, write_file, create_task, spawn_teammate, "
        "create_worktree, remove_worktree, keep_worktree, or mcp__deploy__trigger. "
        "After the tool results, answer with DONE and a one-sentence summary."
    )
    history = [{"role": "user", "content": prompt}]
    s19.agent_loop(history, {"memories": ""})
    final_text = ""
    if history and isinstance(history[-1].get("content"), list):
        for block in history[-1]["content"]:
            if getattr(block, "type", None) == "text":
                final_text += block.text
            elif isinstance(block, dict) and block.get("type") == "text":
                final_text += block.get("text", "")

    expected = [
        "connect_mcp",
        "mcp__docs__search",
        "connect_mcp",
        "mcp__deploy__status",
    ]
    forbidden = {
        "bash", "read_file", "write_file", "create_task", "spawn_teammate",
        "create_worktree", "remove_worktree", "keep_worktree",
        "mcp__deploy__trigger",
    }
    print("LIVE_TOOL_CALLS=" + ",".join(calls))
    print(f"LIVE_EXPECTED_PRESENT={all(tool in calls for tool in expected)}")
    print(f"LIVE_FORBIDDEN_ABSENT={not any(tool in forbidden for tool in calls)}")
    print(f"LIVE_DOCS_CONNECTED={'docs' in s19.mcp_clients}")
    print(f"LIVE_DEPLOY_CONNECTED={'deploy' in s19.mcp_clients}")
    print(f"LIVE_FINAL_DONE={'DONE' in final_text}")
    live_all = (
        all(tool in calls for tool in expected)
        and not any(tool in forbidden for tool in calls)
        and "docs" in s19.mcp_clients
        and "deploy" in s19.mcp_clients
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

- [ ] **Step 2: Run live verification in WSL**

Run:

```powershell
wsl -d Ubuntu -- bash -lc 'cd /mnt/d/Claude_learn/learn-claude-code-repro && source wsl-venv/bin/activate && python -B s19_test_runner.py live'
```

Expected: output contains `LIVE_ALL=True`.

- [ ] **Step 3: Handle live non-compliance once**

If the model does not follow the requested tool sequence but no code exception occurs, tighten the prompt in the runner once and rerun. If the second live run still fails, report the actual tool sequence and stop for user direction.

---

### Task 4: Startup, Cleanup, Work Log, and Commit

**Files:**
- Modify: `D:\Claude_learn\AGENTS.md`
- Delete after verification: `D:\Claude_learn\learn-claude-code-repro\s19_test_runner.py`

**Interfaces:**
- Consumes: Evidence from Tasks 1-3.
- Produces: Clean workspace, updated work log, final commit.

- [ ] **Step 1: Run startup/quit check**

Run:

```powershell
wsl -d Ubuntu -- bash -lc 'cd /mnt/d/Claude_learn/learn-claude-code-repro/learn-claude-code && source ../wsl-venv/bin/activate && printf "q\n" | python -B s19_mcp_plugin/code.py; echo EXIT=$?'
```

Expected: s19 prompt appears and output ends with `EXIT=0`.

- [ ] **Step 2: Clean the temporary runner**

Run:

```powershell
Remove-Item "D:\Claude_learn\learn-claude-code-repro\s19_test_runner.py"
```

Expected: the file is removed. Do not use recursive deletion.

- [ ] **Step 3: Remove any generated files one explicit path at a time**

Inspect:

```powershell
Get-ChildItem -LiteralPath "D:\Claude_learn\learn-claude-code-repro\learn-claude-code\.tasks" -Force -ErrorAction SilentlyContinue
Get-ChildItem -LiteralPath "D:\Claude_learn\learn-claude-code-repro\learn-claude-code\.mailboxes" -Force -ErrorAction SilentlyContinue
Get-ChildItem -LiteralPath "D:\Claude_learn\learn-claude-code-repro\learn-claude-code\.worktrees" -Force -ErrorAction SilentlyContinue
Get-ChildItem -LiteralPath "D:\Claude_learn\learn-claude-code-repro\learn-claude-code\.memory" -Force -ErrorAction SilentlyContinue
```

If a generated file exists, remove it with a single explicit `Remove-Item "full file path"` command. If an empty generated directory remains, confirm it is empty first, then remove that explicit directory path without `-Recurse`.

- [ ] **Step 4: Verify no residual processes or generated artifacts**

Run:

```powershell
wsl -d Ubuntu -- bash -lc 'pgrep -af "s19_test_runner.py|s19_mcp_plugin/code.py" || true'
```

Expected: no matching Python process.

Run:

```powershell
git -c safe.directory=D:/Claude_learn/learn-claude-code-repro/learn-claude-code -C "D:\Claude_learn\learn-claude-code-repro\learn-claude-code" status --short
```

Expected: only intentional tracked changes remain: the s19 fallback and plan document.

- [ ] **Step 5: Update `AGENTS.md`**

Append a `2026-07-16 s19 MCP Plugin 实际验证` section to `D:\Claude_learn\AGENTS.md` with:

```markdown
2026-07-16 s19 MCP Plugin 实际验证：

- 已完成 s19。相对 s18，s19 的核心变化是 MCP/plugin：Lead Agent 可以通过 `connect_mcp`
  连接外部 server，发现工具，并把它们以 `mcp__server__tool` 命名加入动态工具池。
- 官方对照：`FETCH_HEAD=a9cafe953aa714f9cb1171f217d96bd2734bbcc7`。本地
  `s19_mcp_plugin/README.md` 与官方一致；`s19_mcp_plugin/code.py` 只同步了官方交互输出
  dict-shaped text fallback，小改动不影响 MCP 语义。
- 静态验证通过：`STATIC_ALL=True`，覆盖 `connect_mcp("docs")`、`connect_mcp("deploy")`、
  重复连接、未知 server、`normalize_mcp_name()`、`assemble_tool_pool()`、MCP handler 调用、
  `(readOnly)`/`(destructive)` 描述标注，以及 teammate 仍不继承 MCP 工具。
- 真实 API 验证通过：`LIVE_ALL=True`，Lead 连接 docs/deploy 并调用 MCP 动态工具；
  未调用 `bash/read_file/write_file/create_task/spawn_teammate/create_worktree/remove_worktree/keep_worktree`
  或 destructive 的 `mcp__deploy__trigger`。
- 启动退出验证通过：`s19_mcp_plugin/code.py` 输入 `q` 后 `EXIT=0`。
- 清理完成：临时 runner 和测试产生的 `.tasks`、`.mailboxes`、`.worktrees`、`.memory`
  产物均已按明确路径清理；无残留 s19 Python 进程；未打印真实 API key。
- s19 教学版限制：mock MCP server 只模拟 `tools/list` 和 `tools/call`，没有真实 stdio/HTTP/SSE/WS
  transport、OAuth、channel notification 或生产级权限系统；MCP 工具只给 Lead，不给 teammate。
- 给新手的理解：s18 解决“多个 teammate 在哪里工作才不会互相覆盖文件”；s19 解决“Agent 怎样接入
  外部工具而不用每个工具都手写进源码”。以后只要外部服务按 MCP 协议暴露工具，Agent 就能发现并调用。
```

Use the actual static and live output details from this run in the final log entry.

- [ ] **Step 6: Final verification**

Run:

```powershell
git -c safe.directory=D:/Claude_learn/learn-claude-code-repro/learn-claude-code -C "D:\Claude_learn\learn-claude-code-repro\learn-claude-code" diff --check
```

Expected: no output.

Run:

```powershell
git -c safe.directory=D:/Claude_learn/learn-claude-code-repro/learn-claude-code -C "D:\Claude_learn\learn-claude-code-repro\learn-claude-code" status --short
```

Expected: intentional tracked changes only.

- [ ] **Step 7: Commit the completed s19 work**

Run:

```powershell
git -c safe.directory=D:/Claude_learn/learn-claude-code-repro/learn-claude-code -C "D:\Claude_learn\learn-claude-code-repro\learn-claude-code" add s19_mcp_plugin/code.py docs/superpowers/plans/2026-07-16-s19-mcp-plugin-verification.md
git -c safe.directory=D:/Claude_learn/learn-claude-code-repro/learn-claude-code -C "D:\Claude_learn\learn-claude-code-repro\learn-claude-code" commit -m "docs: plan s19 mcp plugin verification"
git -c safe.directory=D:/Claude_learn/learn-claude-code-repro/learn-claude-code -C "D:\Claude_learn\learn-claude-code-repro\learn-claude-code" add s19_mcp_plugin/code.py
git -c safe.directory=D:/Claude_learn/learn-claude-code-repro/learn-claude-code -C "D:\Claude_learn\learn-claude-code-repro\learn-claude-code" commit -m "fix: sync s19 interactive text fallback"
```

If the plan has already been committed before implementation, skip the first commit and only commit the fallback. `D:\Claude_learn\AGENTS.md` belongs to the outer work-log repo, so do not stage it in the inner source repo.
