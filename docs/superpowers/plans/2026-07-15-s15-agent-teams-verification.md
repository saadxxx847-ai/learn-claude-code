# s15 Agent Teams Verification Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Verify upstream parity and prove with bounded no-API and live API tests that s15 can spawn two read-only teammates, exchange file-mailbox messages, inject both reports into Lead history, and synthesize their results.

**Architecture:** Keep project source unchanged unless a reproducible defect is found. Use one temporary external runner with `static` and `live` modes: static mode verifies deterministic MessageBus and registry behavior; live mode wraps the existing Anthropic client to record every actor's tool calls while exercising the real Lead and teammate loops.

**Tech Stack:** Python 3.14 in WSL, Anthropic Python SDK through the configured SiliconFlow endpoint, `python-dotenv`, PowerShell, Git.

## Global Constraints

- Work in `D:\Claude_learn\learn-claude-code-repro\learn-claude-code`; this is the inner project repository.
- Do not print or expose `ANTHROPIC_API_KEY`.
- Teammates may use only `read_file` and `send_message` during the live test.
- Spawn exactly two live teammates named `alice` and `bob`.
- Use fixed API and overall wait limits; do not allow unbounded loops.
- Run Python with `-B` so tests do not create `__pycache__`.
- Never use recursive or bulk deletion. Delete one explicit file path at a time and remove a directory only after proving it is empty.
- Preserve unrelated user changes. Do not reset or roll back the worktree.
- Append final operational evidence and the beginner-facing chapter explanation to `D:\Claude_learn\AGENTS.md`.

---

### Task 1: Confirm repository safety and upstream parity

**Files:**
- Read: `D:\Claude_learn\learn-claude-code-repro\learn-claude-code\s15_agent_teams\code.py`
- Read: `D:\Claude_learn\learn-claude-code-repro\learn-claude-code\s15_agent_teams\README.md`
- Read: `D:\Claude_learn\learn-claude-code-repro\learn-claude-code\.env`

**Interfaces:**
- Consumes: local `main`, official `shareAI-lab/learn-claude-code` `main`, existing ignored `.env`.
- Produces: exact upstream commit ID, `CODE_MATCH` and `README_MATCH` booleans, clean baseline status.

- [ ] **Step 1: Verify the correct repository and secret handling**

Run:

```powershell
git rev-parse --show-toplevel
git status --short
git check-ignore -v .env
git ls-files .env
```

Expected: root is `D:/Claude_learn/learn-claude-code-repro/learn-claude-code`; status has no unexpected changes; `.env` is ignored and `git ls-files .env` prints nothing.

- [ ] **Step 2: Fetch official current `main` without changing the branch**

Run:

```powershell
git fetch https://github.com/shareAI-lab/learn-claude-code.git main
git log -1 --format='%H %cI %s' FETCH_HEAD
```

Expected: fetch succeeds and prints the official commit ID. `FETCH_HEAD` changes, but project files and the checked-out branch do not.

- [ ] **Step 3: Compare s15 files after normalizing line endings**

Run:

```powershell
$localCode=(Get-Content -Raw -Encoding UTF8 's15_agent_teams\code.py') -replace "`r`n","`n"
$upCode=(git show FETCH_HEAD:s15_agent_teams/code.py) -join "`n"
$upCode += "`n"
"CODE_MATCH=$($localCode -eq $upCode)"
$localReadme=(Get-Content -Raw -Encoding UTF8 's15_agent_teams\README.md') -replace "`r`n","`n"
$upReadme=(git show FETCH_HEAD:s15_agent_teams/README.md) -join "`n"
$upReadme += "`n"
"README_MATCH=$($localReadme -eq $upReadme)"
```

Expected: `CODE_MATCH=True` and `README_MATCH=True`. If either is false, inspect the exact diff before testing and do not overwrite the local file.

---

### Task 2: Build and run the no-API MessageBus verification

**Files:**
- Create temporarily: `D:\Claude_learn\learn-claude-code-repro\s15_test_runner.py`
- Test: `D:\Claude_learn\learn-claude-code-repro\learn-claude-code\s15_agent_teams\code.py`

**Interfaces:**
- Consumes: `MessageBus.send`, `MessageBus.read_inbox`, `active_teammates`, `spawn_teammate_thread`, `TOOLS`.
- Produces: `STATIC_ALL=True` plus named evidence for message shape, destructive reads, two-sender Lead inbox, duplicate-name protection, teammate tool definitions, ten-round bound, and Lead tools.

- [ ] **Step 1: Create the focused two-mode runner**

Create `D:\Claude_learn\learn-claude-code-repro\s15_test_runner.py` with exactly this content:

```python
#!/usr/bin/env python3
"""Focused s15 verification runner. Run with ``static`` or ``live``."""

import importlib.util
import sys
import threading
import time
from pathlib import Path
from types import SimpleNamespace


REPO = Path(__file__).parent / "learn-claude-code"
MODULE_PATH = REPO / "s15_agent_teams" / "code.py"


def load_module():
    print("STAGE_LOAD_MODULE_BEGIN", flush=True)
    spec = importlib.util.spec_from_file_location("s15_under_test", MODULE_PATH)
    module = importlib.util.module_from_spec(spec)
    sys.modules[spec.name] = module
    spec.loader.exec_module(module)
    print("STAGE_LOAD_MODULE_END", flush=True)
    return module


def wait_for(predicate, timeout):
    deadline = time.monotonic() + timeout
    while time.monotonic() < deadline:
        if predicate():
            return True
        time.sleep(0.1)
    return False


def run_static():
    module = load_module()
    checks = {}

    module.BUS.send("alice", "bob", "HELLO_BOB_15", "message")
    bob_first = module.BUS.read_inbox("bob")
    bob_second = module.BUS.read_inbox("bob")
    checks["message_shape"] = (
        len(bob_first) == 1
        and bob_first[0]["from"] == "alice"
        and bob_first[0]["to"] == "bob"
        and bob_first[0]["content"] == "HELLO_BOB_15"
        and bob_first[0]["type"] == "message"
        and isinstance(bob_first[0]["ts"], float)
    )
    checks["destructive_read"] = bob_second == []

    module.BUS.send("alice", "lead", "ALICE_STATIC_15", "result")
    module.BUS.send("bob", "lead", "BOB_STATIC_15", "result")
    lead_messages = module.BUS.read_inbox("lead")
    checks["two_sender_inbox"] = (
        {m["from"] for m in lead_messages} == {"alice", "bob"}
        and {m["content"] for m in lead_messages}
        == {"ALICE_STATIC_15", "BOB_STATIC_15"}
    )

    module.active_teammates["duplicate"] = True
    duplicate_result = module.spawn_teammate_thread(
        "duplicate", "reader", "This thread must not start."
    )
    module.active_teammates.pop("duplicate", None)
    checks["duplicate_guard"] = duplicate_result == "Teammate 'duplicate' already exists"

    source = MODULE_PATH.read_text(encoding="utf-8")
    subtools_text = source.split("sub_tools = [", 1)[1].split("sub_handlers =", 1)[0]
    checks["teammate_tools"] = all(
        f'{{"name": "{name}"' in subtools_text
        for name in ("bash", "read_file", "write_file", "send_message")
    ) and '"name": "spawn_teammate"' not in subtools_text
    checks["ten_round_bound"] = "for _ in range(10):" in source

    lead_tools = {tool["name"] for tool in module.TOOLS}
    checks["lead_team_tools"] = {
        "spawn_teammate", "send_message", "check_inbox"
    }.issubset(lead_tools)

    for name, passed in checks.items():
        print(f"STATIC_{name.upper()}={passed}")
    print(f"STATIC_ALL={all(checks.values())}")
    if not all(checks.values()):
        raise SystemExit(1)


class TracingMessages:
    def __init__(self, real_messages):
        self.real_messages = real_messages
        self.calls = {"lead": [], "alice": [], "bob": []}

    def create(self, **kwargs):
        response = self.real_messages.create(**kwargs)
        system = kwargs.get("system", "")
        actor = "lead"
        if "You are 'alice'" in system:
            actor = "alice"
        elif "You are 'bob'" in system:
            actor = "bob"
        for block in response.content:
            if getattr(block, "type", None) == "tool_use":
                self.calls[actor].append(block.name)
        return response


def run_live():
    module = load_module()
    real_client = module.client.with_options(timeout=75.0)
    tracer = TracingMessages(real_client.messages)
    module.client = SimpleNamespace(messages=tracer)
    spawned_names = set()
    original_spawn = module.spawn_teammate_thread

    def traced_spawn(name, role, prompt):
        spawned_names.add(name)
        return original_spawn(name, role, prompt)

    module.spawn_teammate_thread = traced_spawn

    alice_prompt = (
        "Use read_file exactly once on s15_agent_teams/README.md. Then use send_message "
        "exactly once to lead with a concise explanation containing ALICE_S15. "
        "Do not call bash, write_file, or any other tool. After sending, reply ALICE_S15 and stop."
    )
    bob_prompt = (
        "Use read_file exactly once on s15_agent_teams/code.py. Then use send_message "
        "exactly once to lead with findings about MessageBus, teammate tools, and the ten-round "
        "bound, containing BOB_S15. Do not call bash, write_file, or any other tool. "
        "After sending, reply BOB_S15 and stop."
    )
    lead_prompt = (
        "Spawn exactly two teammates and do nothing else in this turn: alice as a documentation "
        "analyst with this prompt: " + alice_prompt + " Then bob as a source auditor with this "
        "prompt: " + bob_prompt + " Do not call check_inbox or any other tool after spawning. "
        "Reply TEAM_SPAWNED and stop. When inbox reports arrive later, synthesize both and include "
        "the exact markers ALICE_S15 and BOB_S15."
    )

    history = [{"role": "user", "content": lead_prompt}]
    context = module.update_context({}, history)
    module.agent_loop(history, context)
    completed = wait_for(lambda: not module.active_teammates, 150.0)
    inbox = module.BUS.read_inbox("lead") if completed else []
    inbox_text = "\n".join(
        f"From {message['from']}: {message['content'][:500]}" for message in inbox
    )
    history.append({"role": "user", "content": f"[Inbox]\n{inbox_text}"})
    if completed:
        module.agent_loop(history, module.update_context(context, history))

    final_text = repr(history[-1])
    inbox_repr = repr(inbox)
    checks = {
        "spawned_two": spawned_names == {"alice", "bob"},
        "completed": completed,
        "lead_tools": tracer.calls["lead"] == ["spawn_teammate", "spawn_teammate"],
        "alice_tools": tracer.calls["alice"] == ["read_file", "send_message"],
        "bob_tools": tracer.calls["bob"] == ["read_file", "send_message"],
        "alice_inbox": "ALICE_S15" in inbox_repr,
        "bob_inbox": "BOB_S15" in inbox_repr,
        "inbox_injected": "[Inbox]" in repr(history),
        "lead_synthesis": "ALICE_S15" in final_text and "BOB_S15" in final_text,
    }

    print(f"LIVE_LEAD_TOOLS={','.join(tracer.calls['lead'])}")
    print(f"LIVE_ALICE_TOOLS={','.join(tracer.calls['alice'])}")
    print(f"LIVE_BOB_TOOLS={','.join(tracer.calls['bob'])}")
    print(f"LIVE_INBOX_SENDERS={','.join(sorted({m['from'] for m in inbox}))}")
    for name, passed in checks.items():
        print(f"LIVE_{name.upper()}={passed}")
    print(f"LIVE_ALL={all(checks.values())}")
    if not all(checks.values()):
        raise SystemExit(1)


if __name__ == "__main__":
    if len(sys.argv) != 2 or sys.argv[1] not in {"static", "live"}:
        raise SystemExit("usage: s15_test_runner.py static|live")
    if sys.argv[1] == "static":
        run_static()
    else:
        run_live()
```

- [ ] **Step 2: Run the no-API mode in WSL**

Run:

```powershell
wsl.exe -d Ubuntu -- bash -lc "cd /mnt/d/Claude_learn/learn-claude-code-repro/learn-claude-code && timeout 120s /mnt/d/Claude_learn/learn-claude-code-repro/wsl-venv/bin/python -u -B /mnt/d/Claude_learn/learn-claude-code-repro/s15_test_runner.py static"
```

Expected: named `STATIC_*` checks are `True`, ending with `STATIC_ALL=True`. The long timeout covers the known Anthropic SDK cold import; this mode sends no API requests.

- [ ] **Step 3: Investigate any failure before modifying source**

If the runner exits nonzero, retain its exact output, reproduce the failed named check, compare with `README.md` and upstream, and apply the `systematic-debugging` skill. Do not edit `s15_agent_teams/code.py` until the failing path and root cause are established.

---

### Task 3: Run the bounded two-teammate live API test

**Files:**
- Execute: `D:\Claude_learn\learn-claude-code-repro\s15_test_runner.py`
- Read through tools: `s15_agent_teams/README.md`, `s15_agent_teams/code.py`
- Runtime artifacts: `.mailboxes\lead.jsonl`, `.tasks\`.

**Interfaces:**
- Consumes: runner from Task 2, configured SiliconFlow API, `spawn_teammate_thread`, teammate tool loop, MessageBus, Lead `agent_loop`.
- Produces: exact per-actor tool call lists, two independent inbox reports, `[Inbox]` history injection, Lead synthesis, `LIVE_ALL=True`.

- [ ] **Step 1: Confirm no pre-existing runtime data would be overwritten**

Run:

```powershell
@('.mailboxes','.tasks','.scheduled_tasks.json') | ForEach-Object { "$_ EXISTS=$(Test-Path -LiteralPath $_)" }
```

Expected: no user-owned runtime data is present. If a path exists, inspect it and stop rather than deleting or overwriting it.

- [ ] **Step 2: Execute the real two-teammate test**

Run:

```powershell
wsl.exe -d Ubuntu -- bash -lc "cd /mnt/d/Claude_learn/learn-claude-code-repro/learn-claude-code && timeout 360s /mnt/d/Claude_learn/learn-claude-code-repro/wsl-venv/bin/python -u -B /mnt/d/Claude_learn/learn-claude-code-repro/s15_test_runner.py live"
```

Expected output includes:

```text
LIVE_ALICE_TOOLS=read_file,send_message
LIVE_BOB_TOOLS=read_file,send_message
LIVE_INBOX_SENDERS=alice,bob
LIVE_SPAWNED_TWO=True
LIVE_COMPLETED=True
LIVE_INBOX_INJECTED=True
LIVE_LEAD_SYNTHESIS=True
LIVE_ALL=True
```

The Lead tool list must contain exactly two `spawn_teammate` calls before synthesis and no file-writing or destructive tools.

- [ ] **Step 3: Check for a timed-out explicit process if necessary**

Only if the command times out, run:

```powershell
wsl.exe -d Ubuntu -- bash -lc "pgrep -af 's15_test_runner.py|s15_agent_teams/code.py' || true"
```

Expected: identify the exact runner PID. Terminate only that PID if it remains; never use a name-wide or recursive cleanup command.

---

### Task 4: Clean artifacts and perform fresh verification

**Files:**
- Delete: `D:\Claude_learn\learn-claude-code-repro\s15_test_runner.py`
- Delete if present: `D:\Claude_learn\learn-claude-code-repro\learn-claude-code\.mailboxes\lead.jsonl`
- Delete if present: other individually listed `.mailboxes\*.jsonl` created by the test.
- Remove if empty: `.mailboxes`, `.tasks`.

**Interfaces:**
- Consumes: concrete artifacts produced by Tasks 2 and 3.
- Produces: no test files, no empty runtime directories, no cache, no s15 process, clean source diff.

- [ ] **Step 1: Enumerate artifacts before deleting anything**

Run:

```powershell
Get-ChildItem -Force -LiteralPath '.mailboxes' -ErrorAction SilentlyContinue | Select-Object FullName,Length
Get-ChildItem -Force -LiteralPath '.tasks' -ErrorAction SilentlyContinue | Select-Object FullName,Length
```

Expected: only test-created mailbox files are listed and `.tasks` is empty. If anything else appears, stop and preserve it.

- [ ] **Step 2: Delete each listed test file by its exact path**

Use `apply_patch` to delete `D:\Claude_learn\learn-claude-code-repro\s15_test_runner.py`. For each mailbox JSONL shown in Step 1, run one explicit command such as:

```powershell
Remove-Item -LiteralPath 'D:\Claude_learn\learn-claude-code-repro\learn-claude-code\.mailboxes\lead.jsonl'
```

Do not use wildcards, loops that delete multiple files, or recursive deletion.

- [ ] **Step 3: Remove only proven-empty directories**

For each directory, count contents first. If and only if the count is zero, run one explicit `Remove-Item -LiteralPath` command for `.mailboxes`, then separately for `.tasks`.

- [ ] **Step 4: Run fresh completion checks**

Run:

```powershell
git status --short
git diff --exit-code
git check-ignore -v .env
git ls-files .env
@('D:\Claude_learn\learn-claude-code-repro\s15_test_runner.py','.mailboxes','.tasks','s15_agent_teams\__pycache__') | ForEach-Object { "EXISTS $($_)=$(Test-Path -LiteralPath $_)" }
wsl.exe -d Ubuntu -- bash -lc "pgrep -af 's15_test_runner.py|s15_agent_teams/code.py' || true"
```

Expected: project source diff is empty apart from already committed planning documents, `.env` remains ignored and untracked, all artifact checks are false, and `pgrep` shows only the check command itself.

---

### Task 5: Record and explain the completed chapter

**Files:**
- Modify: `D:\Claude_learn\AGENTS.md`
- Read: `D:\Claude_learn\learn-claude-code-repro\learn-claude-code\docs\superpowers\specs\2026-07-15-s15-agent-teams-verification-design.md`
- Read: `D:\Claude_learn\learn-claude-code-repro\learn-claude-code\docs\superpowers\plans\2026-07-15-s15-agent-teams-verification.md`

**Interfaces:**
- Consumes: exact upstream commit, all `STATIC_*` and `LIVE_*` output, cleanup checks, API timing and tool lists.
- Produces: dated s15 work-log section and beginner-facing completion explanation; next chapter set to `s16_team_protocols`.

- [ ] **Step 1: Append a dated s15 section to `AGENTS.md`**

Use `apply_patch`. Record these concrete categories with the actual observed values from the run:

- s15's purpose and difference from s14 and s06;
- upstream commit and parity booleans;
- each no-API MessageBus result;
- Lead, Alice, and Bob tool call lists;
- teammate completion, inbox sender, injection, and synthesis results;
- any failure investigation and source fix, or explicitly state that source remained unchanged;
- API call scope and bounded-loop precautions;
- every generated file and exact cleanup result;
- final Git/process verification;
- recommendation to start `s16_team_protocols` next.

- [ ] **Step 2: Verify the UTF-8 log and required evidence**

Run:

```powershell
$log='D:\Claude_learn\AGENTS.md'
$text=[System.IO.File]::ReadAllText($log,[System.Text.UTF8Encoding]::new($false,$true))
"UTF8_STRICT_READ=True"
"HAS_S15=$($text.Contains('s15 Agent Teams 实际验证'))"
"HAS_STATIC=$($text.Contains('STATIC_ALL=True'))"
"HAS_LIVE=$($text.Contains('LIVE_ALL=True'))"
"HAS_S16=$($text.Contains('s16_team_protocols'))"
```

Expected: all four booleans are `True`.

- [ ] **Step 3: Apply the verification-before-completion gate**

Re-run the full artifact, Git, process, and log checks from Task 4 Step 4 and Task 5 Step 2. Read the complete output before claiming s15 is complete.

- [ ] **Step 4: Explain s15 to the user in plain Chinese**

The final response must explain:

- s14 gives one Agent scheduled work; s15 lets a Lead split large work among persistent teammates;
- s06 subagents are one-shot and only return a final result, while s15 teammates have mailboxes and can exchange messages;
- the live test used two read-only teammates and what each proved;
- teaching limitations: no mailbox file lock, maximum ten rounds, no permission bubbling or graceful shutdown yet;
- cleanup and repository state;
- the next chapter is s16, which adds structured team protocols and graceful shutdown.
