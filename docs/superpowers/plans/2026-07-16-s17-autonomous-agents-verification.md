# s17 Autonomous Agents Verification Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Verify `s17_autonomous_agents` against the current upstream lesson and prove with a bounded live run that autonomous teammates can claim dependency-aware tasks, do small real work, complete tasks, and shut down cleanly.

**Architecture:** Keep production code unchanged unless upstream comparison or a failing deterministic check proves a real defect. Use one temporary external Python runner with `static` and `live` modes: static mode exercises task-board, idle-poll, owner, dependency, and protocol behavior without API calls; live mode wraps the existing client and message bus to trace real Lead/Alice/Bob tool calls and final task state. Record the evidence in `D:\Claude_learn\AGENTS.md`, then remove every temporary artifact by explicit path.

**Tech Stack:** Python 3.14 in the existing WSL virtual environment, Anthropic-compatible SiliconFlow API, Python `threading`, JSON task files, JSONL mailboxes, Git, PowerShell, WSL.

## Global Constraints

- Work in the inner project repository: `D:\Claude_learn\learn-claude-code-repro\learn-claude-code`.
- Do not print or inspect the real API key.
- Compare against upstream `shareAI-lab/learn-claude-code` before deciding whether s17 is complete.
- Prefer real API validation when bounded and meaningful.
- Temporary live proof files may be created only under `s17_live_artifacts/`.
- Delete files one explicit path at a time.
- Remove `.tasks`, `.mailboxes`, `.memory`, and `s17_live_artifacts` only after proving each directory is empty.
- Never use recursive deletion or bulk deletion.

---

### Task 1: Establish Clean Baseline And Classify Upstream Drift

**Files:**
- Inspect: `s17_autonomous_agents/code.py`
- Inspect: `s17_autonomous_agents/README.md`
- Inspect: `.env`
- Inspect: `D:\Claude_learn\AGENTS.md`

**Interfaces:**
- Consumes: existing Git checkout and upstream `FETCH_HEAD`.
- Produces: baseline evidence, upstream diff classification, and a decision about whether a source sync is required.

- [ ] **Step 1: Confirm repository root and secret safety**

Run from PowerShell:

```powershell
git -c safe.directory='D:/Claude_learn/learn-claude-code-repro/learn-claude-code' rev-parse --show-toplevel
git -c safe.directory='D:/Claude_learn/learn-claude-code-repro/learn-claude-code' check-ignore -v .env
git -c safe.directory='D:/Claude_learn/learn-claude-code-repro/learn-claude-code' ls-files .env
git -c safe.directory='D:/Claude_learn/learn-claude-code-repro/learn-claude-code' status --short
git -c safe.directory='D:/Claude_learn/learn-claude-code-repro/learn-claude-code' diff --check
```

Expected:

```text
D:/Claude_learn/learn-claude-code-repro/learn-claude-code
.gitignore:<line>:.env    .env
```

`git ls-files .env` prints nothing, `git diff --check` exits 0, and `git status --short` contains no unexplained changes.

- [ ] **Step 2: Fetch upstream without merging**

Run:

```powershell
git -c safe.directory='D:/Claude_learn/learn-claude-code-repro/learn-claude-code' fetch https://github.com/shareAI-lab/learn-claude-code.git main
git -c safe.directory='D:/Claude_learn/learn-claude-code-repro/learn-claude-code' show --oneline -s FETCH_HEAD
```

Expected: `FETCH_HEAD` resolves to current upstream `main`, observed during design as `a9cafe9 Merge pull request #433 from Bill-Billion/codex/update-env-models`.

- [ ] **Step 3: Compare s17 against upstream**

Run:

```powershell
$localCode = (Get-Content -Raw -Encoding UTF8 -LiteralPath 's17_autonomous_agents\code.py') -replace "`r`n","`n"
$upCode = (git -c safe.directory='D:/Claude_learn/learn-claude-code-repro/learn-claude-code' show FETCH_HEAD:s17_autonomous_agents/code.py) -join "`n"
$upCode = $upCode -replace "`r`n","`n"
'CODE_MATCH=' + ($localCode -eq $upCode)
$localReadme = (Get-Content -Raw -Encoding UTF8 -LiteralPath 's17_autonomous_agents\README.md') -replace "`r`n","`n"
$upReadme = (git -c safe.directory='D:/Claude_learn/learn-claude-code-repro/learn-claude-code' show FETCH_HEAD:s17_autonomous_agents/README.md) -join "`n"
$upReadme = $upReadme -replace "`r`n","`n"
'README_MATCH=' + ($localReadme -eq $upReadme)
git -c safe.directory='D:/Claude_learn/learn-claude-code-repro/learn-claude-code' diff --stat FETCH_HEAD -- s17_autonomous_agents/code.py s17_autonomous_agents/README.md
```

Expected before any sync, based on design exploration:

```text
CODE_MATCH=False
README_MATCH=False
```

Known differences to inspect:

```powershell
git -c safe.directory='D:/Claude_learn/learn-claude-code-repro/learn-claude-code' diff --unified=80 FETCH_HEAD -- s17_autonomous_agents/code.py
git -c safe.directory='D:/Claude_learn/learn-claude-code-repro/learn-claude-code' diff --unified=60 FETCH_HEAD -- s17_autonomous_agents/README.md
```

Expected classification:

- upstream `cbb3bd8` removed the duplicate `idle_poll` name parameter;
- upstream `f366a86` synced README snippets to that signature;
- upstream `4e594bb` added dict-shaped text printing in the interactive loop.

- [ ] **Step 4: Decide whether to sync local s17 source**

If the diff is only the known upstream fixes, plan to apply those exact changes in Task 3 after the static runner produces named failing evidence:

```text
STATIC_UPSTREAM_IDLE_SIGNATURE=False
STATIC_DICT_TEXT_FALLBACK=False
```

If a different s17 content diff appears, stop before editing and inspect that diff under `systematic-debugging`.

- [ ] **Step 5: Check runtime artifact directories before testing**

Run:

```powershell
Get-ChildItem -Force .tasks -ErrorAction SilentlyContinue
Get-ChildItem -Force .mailboxes -ErrorAction SilentlyContinue
Get-ChildItem -Force .memory -ErrorAction SilentlyContinue
Get-ChildItem -Force .scheduled_tasks.json -ErrorAction SilentlyContinue
Test-Path "D:\Claude_learn\learn-claude-code-repro\s17_test_runner.py"
Test-Path "D:\Claude_learn\learn-claude-code-repro\learn-claude-code\s17_live_artifacts"
```

Expected: directories are absent or empty, no existing runner exists, and no `s17_live_artifacts` directory exists. If any directory contains user data, stop and do not consume or delete it.

### Task 2: Create The Temporary s17 Runner

**Files:**
- Create temporarily: `D:\Claude_learn\learn-claude-code-repro\s17_test_runner.py`
- Test: `s17_autonomous_agents/code.py`

**Interfaces:**
- Consumes: `s17_autonomous_agents/code.py` module functions.
- Produces: `static` and `live` runner modes with named evidence lines.

- [ ] **Step 1: Create the runner with `apply_patch`**

Use `apply_patch` to create `D:\Claude_learn\learn-claude-code-repro\s17_test_runner.py` with this content:

```python
import importlib.util
import inspect
import json
import sys
import time
from pathlib import Path
from types import SimpleNamespace


REPO = Path("/mnt/d/Claude_learn/learn-claude-code-repro/learn-claude-code")
MODULE_PATH = REPO / "s17_autonomous_agents" / "code.py"
ARTIFACT_DIR = REPO / "s17_live_artifacts"


def load_module():
    spec = importlib.util.spec_from_file_location("s17_under_test", MODULE_PATH)
    module = importlib.util.module_from_spec(spec)
    sys.modules[spec.name] = module
    spec.loader.exec_module(module)
    return module


def require(condition, label, detail=""):
    if not condition:
        raise AssertionError(f"{label}: {detail}")
    print(f"{label}=True")


def wait_until(predicate, label, timeout=150.0, interval=0.25):
    deadline = time.monotonic() + timeout
    while time.monotonic() < deadline:
        value = predicate()
        if value:
            return value
        time.sleep(interval)
    raise TimeoutError(f"Timed out waiting for {label}")


def read_task_files(module):
    tasks = {}
    for path in sorted(module.TASKS_DIR.glob("task_*.json")):
        data = json.loads(path.read_text())
        tasks[data["id"]] = data
    return tasks


def peek_mailbox(module, agent):
    path = module.MAILBOX_DIR / f"{agent}.jsonl"
    if not path.exists():
        return []
    return [json.loads(line) for line in path.read_text().splitlines()
            if line.strip()]


def clear_runtime(module):
    module.pending_requests.clear()
    module.active_teammates.clear()


def run_static():
    module = load_module()
    clear_runtime(module)
    module.IDLE_POLL_INTERVAL = 0.05
    module.IDLE_TIMEOUT = 0.20

    signature = inspect.signature(module.idle_poll)
    require(list(signature.parameters) == ["name", "messages", "role"],
            "STATIC_UPSTREAM_IDLE_SIGNATURE",
            list(signature.parameters))

    source = MODULE_PATH.read_text()
    require("elif isinstance(block, dict) and block.get(\"type\") == \"text\"" in source,
            "STATIC_DICT_TEXT_FALLBACK")

    dep = module.create_task("s17 static dependency", "dependency first")
    blocked = module.create_task(
        "s17 static blocked", "blocked until dependency",
        blockedBy=[dep.id],
    )
    owned = module.create_task("s17 static owned", "owned task")
    owned.owner = "alice"
    module.save_task(owned)

    available_ids = [task["id"] for task in module.scan_unclaimed_tasks()]
    require(dep.id in available_ids, "STATIC_DEP_VISIBLE")
    require(blocked.id not in available_ids, "STATIC_BLOCKED_HIDDEN")
    require(owned.id not in available_ids, "STATIC_OWNED_HIDDEN")

    blocked_claim = module.claim_task(blocked.id, "alice")
    require("Cannot start" in blocked_claim and "blocked by" in blocked_claim,
            "STATIC_BLOCKED_CLAIM_REJECTED", blocked_claim)

    dep_claim = module.claim_task(dep.id, "alice")
    require(dep_claim.startswith("Claimed "), "STATIC_CLAIM_SUCCESS", dep_claim)
    dep_after_claim = module.load_task(dep.id)
    require(dep_after_claim.owner == "alice", "STATIC_OWNER_RECORDED")
    require(dep_after_claim.status == "in_progress", "STATIC_STATUS_IN_PROGRESS")

    duplicate_claim = module.claim_task(dep.id, "bob")
    require("cannot claim" in duplicate_claim, "STATIC_IN_PROGRESS_REJECTED",
            duplicate_claim)

    dep_complete = module.complete_task(dep.id)
    require(dep_complete.startswith("Completed "), "STATIC_COMPLETE_SUCCESS",
            dep_complete)
    require("Unblocked: s17 static blocked" in dep_complete,
            "STATIC_COMPLETE_REPORTS_UNBLOCKED", dep_complete)

    available_after = [task["id"] for task in module.scan_unclaimed_tasks()]
    require(blocked.id in available_after, "STATIC_DEPENDENT_VISIBLE_AFTER_COMPLETE")

    missing = module.create_task("s17 static missing dep", "missing dep",
                                 blockedBy=["task_missing_static"])
    missing_claim = module.claim_task(missing.id, "alice")
    require("missing deps" in missing_claim, "STATIC_MISSING_DEP_REJECTED",
            missing_claim)

    teammate_source = source[
        source.index("def spawn_teammate_thread"):
        source.index("def _teammate_submit_plan")
    ]
    require('"list_tasks"' in teammate_source, "STATIC_TEAMMATE_HAS_LIST_TASKS")
    require('"claim_task"' in teammate_source, "STATIC_TEAMMATE_HAS_CLAIM_TASK")
    require('"complete_task"' in teammate_source, "STATIC_TEAMMATE_HAS_COMPLETE_TASK")
    require('"spawn_teammate"' not in teammate_source,
            "STATIC_TEAMMATE_CANNOT_SPAWN")

    auto = module.create_task("s17 static auto claim", "idle should claim")
    messages = []
    idle_result = module.idle_poll("alice", messages, "static tester")
    require(idle_result == "work", "STATIC_IDLE_AUTOCLAIMS", idle_result)
    auto_after = module.load_task(auto.id)
    require(auto_after.owner == "alice", "STATIC_IDLE_OWNER_RECORDED")
    require(auto_after.status == "in_progress", "STATIC_IDLE_STATUS_IN_PROGRESS")
    require(any("<auto-claimed>" in msg.get("content", "") for msg in messages),
            "STATIC_IDLE_INJECTS_AUTOCLAIM")

    req_id = "req_static_shutdown"
    module.pending_requests[req_id] = module.ProtocolState(
        request_id=req_id,
        type="shutdown",
        sender="lead",
        target="alice",
        status="pending",
        payload="",
    )
    module.BUS.send("lead", "alice", "Please shut down.",
                    "shutdown_request",
                    {"request_id": req_id})
    shutdown_messages = []
    shutdown_result = module.idle_poll("alice", shutdown_messages, "static tester")
    require(shutdown_result == "shutdown", "STATIC_IDLE_SHUTDOWN", shutdown_result)
    lead_inbox = module.consume_lead_inbox(route_protocol=True)
    require(any(m.get("type") == "shutdown_response"
                and m.get("metadata", {}).get("request_id") == req_id
                for m in lead_inbox),
            "STATIC_SHUTDOWN_RESPONSE_SAME_ID")
    require(module.pending_requests[req_id].status == "approved",
            "STATIC_CONSUME_ROUTES_PROTOCOL")

    print("STATIC_ALL=True")


class TracedMessages:
    def __init__(self, original, calls):
        self.original = original
        self.calls = calls

    def create(self, **kwargs):
        response = self.original.create(**kwargs)
        system = kwargs.get("system", "")
        actor = "lead"
        if "You are 'alice'" in str(system):
            actor = "alice"
        elif "You are 'bob'" in str(system):
            actor = "bob"
        for block in response.content:
            if getattr(block, "type", None) == "tool_use":
                self.calls.append({
                    "actor": actor,
                    "tool": block.name,
                    "input": dict(block.input),
                })
                print(f"TRACE_TOOL={actor}:{block.name}")
        return response


class TracedClient:
    def __init__(self, original, calls):
        self.messages = TracedMessages(original.messages, calls)


def run_live():
    module = load_module()
    clear_runtime(module)
    module.IDLE_POLL_INTERVAL = 0.50
    module.IDLE_TIMEOUT = 12.0

    calls = []
    sent = []
    original_send = module.BUS.send

    def traced_send(from_agent, to_agent, content,
                    msg_type="message", metadata=None):
        sent.append({
            "from": from_agent,
            "to": to_agent,
            "content": content,
            "type": msg_type,
            "metadata": dict(metadata or {}),
        })
        print(f"TRACE_BUS={from_agent}:{to_agent}:{msg_type}")
        return original_send(from_agent, to_agent, content,
                             msg_type, metadata)

    module.BUS.send = traced_send
    module.client = TracedClient(module.client.with_options(timeout=75.0), calls)

    alice_prompt = (
        "You are alice. Work autonomously from the task board. "
        "When you own a task whose subject contains ROOT, write exactly "
        "S17_ALICE_ROOT to s17_live_artifacts/alice-root.txt, then call "
        "complete_task for your task. When you own a task whose subject "
        "contains DEPENDENT, write exactly S17_ALICE_DEPENDENT to "
        "s17_live_artifacts/alice-dependent.txt, then call complete_task. "
        "Use only list_tasks, claim_task, complete_task, write_file, and "
        "send_message. Do not use bash or read_file. After completing work, "
        "send lead a concise message containing S17_ALICE_DONE."
    )
    bob_prompt = (
        "You are bob. Work autonomously from the task board. "
        "If you own a task, write a tiny proof file under s17_live_artifacts "
        "with a BOB marker, then complete the task. Use only list_tasks, "
        "claim_task, complete_task, write_file, and send_message. Do not use "
        "bash or read_file. If no task is available, wait idle."
    )

    history = [{
        "role": "user",
        "content": (
            "Create exactly two tasks and spawn exactly two teammates. "
            "First create a ROOT task with subject 's17 live ROOT'. "
            "After you receive its real task id, create a DEPENDENT task "
            "with subject 's17 live DEPENDENT' blockedBy the ROOT task id. "
            "Then spawn alice with this prompt: " + alice_prompt + "\n"
            "Then spawn bob with this prompt: " + bob_prompt + "\n"
            "Do not call claim_task or complete_task as Lead. "
            "Do not assign owners manually. Stop after spawning teammates."
        ),
    }]
    context = module.update_context({}, history)
    module.agent_loop(history, context)

    lead_tools = [c["tool"] for c in calls if c["actor"] == "lead"]
    require(lead_tools.count("create_task") == 2, "LIVE_LEAD_CREATED_TWO_TASKS",
            lead_tools)
    require(lead_tools.count("spawn_teammate") == 2, "LIVE_LEAD_SPAWNED_TWO",
            lead_tools)
    require("claim_task" not in lead_tools and "complete_task" not in lead_tools,
            "LIVE_LEAD_DID_NOT_ASSIGN", lead_tools)

    tasks_initial = read_task_files(module)
    root = next((t for t in tasks_initial.values()
                 if "ROOT" in t["subject"]), None)
    dependent = next((t for t in tasks_initial.values()
                      if "DEPENDENT" in t["subject"]), None)
    require(root is not None, "LIVE_ROOT_TASK_EXISTS")
    require(dependent is not None, "LIVE_DEPENDENT_TASK_EXISTS")
    require(dependent["blockedBy"] == [root["id"]],
            "LIVE_DEPENDENT_BLOCKS_ON_ROOT", dependent["blockedBy"])

    def completed_task_count():
        return sum(1 for t in read_task_files(module).values()
                   if t["status"] == "completed")

    wait_until(lambda: completed_task_count() >= 2,
               "both live tasks completed", timeout=180.0)
    tasks_final = read_task_files(module)
    root_final = tasks_final[root["id"]]
    dependent_final = tasks_final[dependent["id"]]
    require(root_final["status"] == "completed", "LIVE_ROOT_COMPLETED",
            root_final)
    require(dependent_final["status"] == "completed", "LIVE_DEPENDENT_COMPLETED",
            dependent_final)
    require(bool(root_final["owner"]), "LIVE_ROOT_OWNER_RECORDED", root_final)
    require(bool(dependent_final["owner"]), "LIVE_DEPENDENT_OWNER_RECORDED",
            dependent_final)
    require(root_final["owner"] in {"alice", "bob"}, "LIVE_ROOT_OWNER_IS_TEAMMATE",
            root_final)
    require(dependent_final["owner"] in {"alice", "bob"},
            "LIVE_DEPENDENT_OWNER_IS_TEAMMATE", dependent_final)

    proof_files = sorted(ARTIFACT_DIR.glob("*.txt"))
    proof_text = "\n".join(path.read_text() for path in proof_files)
    require(bool(proof_files), "LIVE_PROOF_FILES_EXIST")
    require("S17_" in proof_text, "LIVE_PROOF_MARKER_PRESENT", proof_text)

    teammate_tools = [f"{c['actor']}:{c['tool']}" for c in calls
                      if c["actor"] in {"alice", "bob"}]
    forbidden = [entry for entry in teammate_tools
                 if entry.endswith(":bash") or entry.endswith(":read_file")]
    require(not forbidden, "LIVE_NO_FORBIDDEN_TEAMMATE_TOOLS", forbidden)
    require(any(entry.endswith(":claim_task") for entry in teammate_tools),
            "LIVE_TEAMMATE_CLAIMED_TASK", teammate_tools)
    require(any(entry.endswith(":complete_task") for entry in teammate_tools),
            "LIVE_TEAMMATE_COMPLETED_TASK", teammate_tools)
    require(any(entry.endswith(":write_file") for entry in teammate_tools),
            "LIVE_TEAMMATE_WROTE_PROOF", teammate_tools)

    # Ask active teammates to stop instead of waiting for the full idle timeout.
    for teammate in list(module.active_teammates):
        module.run_request_shutdown(teammate)
    wait_until(lambda: not module.active_teammates,
               "teammates graceful shutdown", timeout=40.0)
    module.consume_lead_inbox(route_protocol=True)
    require(not module.active_teammates, "LIVE_TEAMMATES_STOPPED")

    print("LIVE_LEAD_TOOLS=" + ",".join(lead_tools))
    print("LIVE_TEAMMATE_TOOLS=" + ",".join(teammate_tools))
    print("LIVE_ROOT_OWNER=" + str(root_final["owner"]))
    print("LIVE_DEPENDENT_OWNER=" + str(dependent_final["owner"]))
    print("LIVE_PROOF_FILES=" + ",".join(path.name for path in proof_files))
    print("LIVE_ALL=True")


if __name__ == "__main__":
    if len(sys.argv) != 2 or sys.argv[1] not in {"static", "live"}:
        raise SystemExit("Usage: s17_test_runner.py static|live")
    if sys.argv[1] == "static":
        run_static()
    else:
        run_live()
```

- [ ] **Step 2: Parse-check the runner without importing s17**

Run:

```powershell
wsl.exe -d Ubuntu -- bash -lc "/mnt/d/Claude_learn/learn-claude-code-repro/wsl-venv/bin/python -B -c \"import ast,pathlib; ast.parse(pathlib.Path('/mnt/d/Claude_learn/learn-claude-code-repro/s17_test_runner.py').read_text()); print('RUNNER_AST_OK=True')\""
```

Expected:

```text
RUNNER_AST_OK=True
```

No `__pycache__` file should be created.

### Task 3: Run Static Regressions And Apply Minimal Upstream Sync If Needed

**Files:**
- Test: `D:\Claude_learn\learn-claude-code-repro\s17_test_runner.py`
- Modify if justified: `s17_autonomous_agents/code.py`
- Modify if justified: `s17_autonomous_agents/README.md`

**Interfaces:**
- Consumes: static runner from Task 2.
- Produces: `STATIC_ALL=True`, and possibly a small source sync commit.

- [ ] **Step 1: Run static mode to get RED evidence for known drift**

Run:

```powershell
wsl.exe -d Ubuntu -- bash -lc "cd /mnt/d/Claude_learn/learn-claude-code-repro/learn-claude-code && /mnt/d/Claude_learn/learn-claude-code-repro/wsl-venv/bin/python -B /mnt/d/Claude_learn/learn-claude-code-repro/s17_test_runner.py static"
```

Expected before upstream sync, if local still has the design-observed drift:

```text
AssertionError: STATIC_UPSTREAM_IDLE_SIGNATURE: ['agent_name', 'messages', 'name', 'role']
```

If `STATIC_UPSTREAM_IDLE_SIGNATURE=True` and `STATIC_DICT_TEXT_FALLBACK=True` already pass, skip Steps 2-4 and continue to Step 5.

- [ ] **Step 2: Apply the upstream `idle_poll` signature sync**

Use `apply_patch` to change only these parts of `s17_autonomous_agents/code.py`:

```python
def idle_poll(name: str, messages: list, role: str) -> str:
    """Poll for 60s. Return 'work', 'shutdown', or 'timeout'."""
    for _ in range(IDLE_TIMEOUT // IDLE_POLL_INTERVAL):
        time.sleep(IDLE_POLL_INTERVAL)

        # Check inbox — dispatch protocol messages first
        inbox = BUS.read_inbox(name)
```

and:

```python
            result = claim_task(task["id"], name)
```

and:

```python
            idle_result = idle_poll(name, messages, role)
```

Do not change task semantics, tool schemas, timeouts, or mailbox behavior.

- [ ] **Step 3: Apply the upstream dict text fallback**

Use `apply_patch` to change the interactive printing block in `s17_autonomous_agents/code.py` to:

```python
        for block in history[-1]["content"]:
            if getattr(block, "type", None) == "text":
                print(block.text)
            elif isinstance(block, dict) and block.get("type") == "text":
                print(block.get("text", ""))
```

- [ ] **Step 4: Sync the README snippets to the same signature**

Use `apply_patch` to update only the `idle_poll` snippets in `s17_autonomous_agents/README.md`:

```python
def idle_poll(name, messages, role) -> str:
```

```python
        inbox = BUS.read_inbox(name)
```

```python
            result = claim_task(task["id"], name)
```

```python
    idle_result = idle_poll(name, messages, role)
```

Also update the translation sync footer only if it still differs from upstream:

```markdown
<!-- translation-sync: zh@v2, en@v2, ja@v2 -->
```

- [ ] **Step 5: Rerun static mode and require full GREEN evidence**

Run:

```powershell
wsl.exe -d Ubuntu -- bash -lc "cd /mnt/d/Claude_learn/learn-claude-code-repro/learn-claude-code && /mnt/d/Claude_learn/learn-claude-code-repro/wsl-venv/bin/python -B /mnt/d/Claude_learn/learn-claude-code-repro/s17_test_runner.py static"
```

Expected named evidence:

```text
STATIC_UPSTREAM_IDLE_SIGNATURE=True
STATIC_DICT_TEXT_FALLBACK=True
STATIC_DEP_VISIBLE=True
STATIC_BLOCKED_HIDDEN=True
STATIC_OWNED_HIDDEN=True
STATIC_BLOCKED_CLAIM_REJECTED=True
STATIC_CLAIM_SUCCESS=True
STATIC_OWNER_RECORDED=True
STATIC_STATUS_IN_PROGRESS=True
STATIC_IN_PROGRESS_REJECTED=True
STATIC_COMPLETE_SUCCESS=True
STATIC_COMPLETE_REPORTS_UNBLOCKED=True
STATIC_DEPENDENT_VISIBLE_AFTER_COMPLETE=True
STATIC_MISSING_DEP_REJECTED=True
STATIC_TEAMMATE_HAS_LIST_TASKS=True
STATIC_TEAMMATE_HAS_CLAIM_TASK=True
STATIC_TEAMMATE_HAS_COMPLETE_TASK=True
STATIC_TEAMMATE_CANNOT_SPAWN=True
STATIC_IDLE_AUTOCLAIMS=True
STATIC_IDLE_OWNER_RECORDED=True
STATIC_IDLE_STATUS_IN_PROGRESS=True
STATIC_IDLE_INJECTS_AUTOCLAIM=True
STATIC_IDLE_SHUTDOWN=True
STATIC_SHUTDOWN_RESPONSE_SAME_ID=True
STATIC_CONSUME_ROUTES_PROTOCOL=True
STATIC_ALL=True
```

- [ ] **Step 6: Verify upstream parity after any source sync**

Run the comparison from Task 1 Step 3 again.

Expected after syncing known upstream changes:

```text
CODE_MATCH=True
README_MATCH=True
```

If parity still fails, inspect the diff before proceeding.

- [ ] **Step 7: Commit source sync separately if production files changed**

Run:

```powershell
git -c safe.directory='D:/Claude_learn/learn-claude-code-repro/learn-claude-code' diff --check
git -c safe.directory='D:/Claude_learn/learn-claude-code-repro/learn-claude-code' status --short
```

If only `s17_autonomous_agents/code.py` and `s17_autonomous_agents/README.md` changed intentionally, commit them:

```powershell
git -c safe.directory='D:/Claude_learn/learn-claude-code-repro/learn-claude-code' add s17_autonomous_agents/code.py s17_autonomous_agents/README.md
git -c safe.directory='D:/Claude_learn/learn-claude-code-repro/learn-claude-code' commit -m "fix: sync s17 autonomous agent edge cases"
```

Do not include the temporary runner or outer `AGENTS.md` in this commit.

### Task 4: Run The Bounded Live Autonomous Test

**Files:**
- Test: `D:\Claude_learn\learn-claude-code-repro\s17_test_runner.py`
- Test: `s17_autonomous_agents/code.py`
- Creates temporarily: `s17_live_artifacts/*.txt`
- Creates temporarily: `.tasks/task_*.json`
- Creates temporarily: `.mailboxes/*.jsonl`

**Interfaces:**
- Consumes: static GREEN state from Task 3.
- Produces: `LIVE_ALL=True`, final task JSON state, proof files, and tool traces.

- [ ] **Step 1: Run live mode with an overall timeout**

Run from PowerShell with a command timeout of 420 seconds:

```powershell
wsl.exe -d Ubuntu -- bash -lc "cd /mnt/d/Claude_learn/learn-claude-code-repro/learn-claude-code && /mnt/d/Claude_learn/learn-claude-code-repro/wsl-venv/bin/python -B /mnt/d/Claude_learn/learn-claude-code-repro/s17_test_runner.py live"
```

Expected evidence includes:

```text
LIVE_LEAD_CREATED_TWO_TASKS=True
LIVE_LEAD_SPAWNED_TWO=True
LIVE_LEAD_DID_NOT_ASSIGN=True
LIVE_ROOT_TASK_EXISTS=True
LIVE_DEPENDENT_TASK_EXISTS=True
LIVE_DEPENDENT_BLOCKS_ON_ROOT=True
LIVE_ROOT_COMPLETED=True
LIVE_DEPENDENT_COMPLETED=True
LIVE_ROOT_OWNER_RECORDED=True
LIVE_DEPENDENT_OWNER_RECORDED=True
LIVE_ROOT_OWNER_IS_TEAMMATE=True
LIVE_DEPENDENT_OWNER_IS_TEAMMATE=True
LIVE_PROOF_FILES_EXIST=True
LIVE_PROOF_MARKER_PRESENT=True
LIVE_NO_FORBIDDEN_TEAMMATE_TOOLS=True
LIVE_TEAMMATE_CLAIMED_TASK=True
LIVE_TEAMMATE_COMPLETED_TASK=True
LIVE_TEAMMATE_WROTE_PROOF=True
LIVE_TEAMMATES_STOPPED=True
LIVE_ALL=True
```

Also record:

```text
LIVE_LEAD_TOOLS=...
LIVE_TEAMMATE_TOOLS=...
LIVE_ROOT_OWNER=...
LIVE_DEPENDENT_OWNER=...
LIVE_PROOF_FILES=...
```

If live mode fails, do not immediately rerun. Use the last `TRACE_TOOL` and `TRACE_BUS` lines to classify whether the failure is model tool selection, API timeout, task-board state, dependency unlocking, mailbox delivery, or shutdown.

- [ ] **Step 2: Confirm no lingering s17 process**

Run:

```powershell
wsl.exe -d Ubuntu -- bash -lc "pgrep -af 's17_test_runner.py|s17_autonomous_agents/code.py' || true"
```

Expected: only the short-lived `pgrep` command itself may appear. If a Python runner remains after an outer timeout, terminate only its exact PID.

- [ ] **Step 3: Inspect live artifacts before cleanup**

Run:

```powershell
Get-ChildItem -Force .tasks -ErrorAction SilentlyContinue
Get-ChildItem -Force .mailboxes -ErrorAction SilentlyContinue
Get-ChildItem -Force s17_live_artifacts -ErrorAction SilentlyContinue
```

Expected: only s17 test task files, mailbox files, and proof files created by this runner. Do not delete any unexpected file.

### Task 5: Run Startup Check, Clean Up, And Verify Repository

**Files:**
- Delete: `D:\Claude_learn\learn-claude-code-repro\s17_test_runner.py`
- Delete if present: exact generated files under `.tasks`
- Delete if present: exact generated files under `.mailboxes`
- Delete if present: exact proof files under `s17_live_artifacts`
- Remove only if empty: `.tasks`
- Remove only if empty: `.mailboxes`
- Remove only if empty: `.memory`
- Remove only if empty: `s17_live_artifacts`

**Interfaces:**
- Consumes: static and live evidence.
- Produces: clean workspace and final verification evidence.

- [ ] **Step 1: Run no-API startup-and-quit**

Run:

```powershell
wsl.exe -d Ubuntu -- bash -lc "cd /mnt/d/Claude_learn/learn-claude-code-repro/learn-claude-code && echo q | timeout 120s /mnt/d/Claude_learn/learn-claude-code-repro/wsl-venv/bin/python -B s17_autonomous_agents/code.py; echo EXIT=$?"
```

Expected:

```text
s17: autonomous agents
s17 >>
EXIT=0
```

- [ ] **Step 2: Enumerate exact artifacts**

Run:

```powershell
Get-ChildItem -Force "D:\Claude_learn\learn-claude-code-repro" -Filter "s17_test_runner.py" -ErrorAction SilentlyContinue
Get-ChildItem -Force .tasks -ErrorAction SilentlyContinue
Get-ChildItem -Force .mailboxes -ErrorAction SilentlyContinue
Get-ChildItem -Force .memory -ErrorAction SilentlyContinue
Get-ChildItem -Force s17_live_artifacts -ErrorAction SilentlyContinue
Get-ChildItem -Force "D:\Claude_learn\learn-claude-code-repro\__pycache__" -ErrorAction SilentlyContinue
```

Expected: only explicit s17 runner artifacts and empty runtime directories. Do not delete unexpected files.

- [ ] **Step 3: Delete files one explicit path at a time**

Run only for paths proven to exist. Example commands:

```powershell
Remove-Item "D:\Claude_learn\learn-claude-code-repro\s17_test_runner.py"
Remove-Item ".tasks\task_1700000000_0001.json"
Remove-Item ".tasks\task_1700000000_0002.json"
Remove-Item ".mailboxes\lead.jsonl"
Remove-Item ".mailboxes\alice.jsonl"
Remove-Item ".mailboxes\bob.jsonl"
Remove-Item "s17_live_artifacts\alice-root.txt"
Remove-Item "s17_live_artifacts\alice-dependent.txt"
Remove-Item "s17_live_artifacts\bob-root.txt"
Remove-Item "s17_live_artifacts\bob-dependent.txt"
```

Use the actual filenames from Step 2. Do not use wildcards. Do not use `Remove-Item -Recurse`.

- [ ] **Step 4: Remove only empty directories**

After proving each directory is empty with `Get-ChildItem -Force`, run the applicable commands:

```powershell
Remove-Item ".tasks"
Remove-Item ".mailboxes"
Remove-Item ".memory"
Remove-Item "s17_live_artifacts"
```

Skip any directory that contains an unexpected file.

- [ ] **Step 5: Run final cleanliness checks**

Run:

```powershell
Test-Path "D:\Claude_learn\learn-claude-code-repro\s17_test_runner.py"
Test-Path .tasks
Test-Path .mailboxes
Test-Path .memory
Test-Path s17_live_artifacts
wsl.exe -d Ubuntu -- bash -lc "pgrep -af 's17_test_runner.py|s17_autonomous_agents/code.py' || true"
git -c safe.directory='D:/Claude_learn/learn-claude-code-repro/learn-claude-code' check-ignore -v .env
git -c safe.directory='D:/Claude_learn/learn-claude-code-repro/learn-claude-code' ls-files .env
git -c safe.directory='D:/Claude_learn/learn-claude-code-repro/learn-claude-code' diff --check
git -c safe.directory='D:/Claude_learn/learn-claude-code-repro/learn-claude-code' status --short
```

Expected:

- runner and runtime artifact paths report `False` unless a pre-existing empty directory is intentionally preserved;
- no s17 Python process remains;
- `.env` remains ignored and untracked;
- `git diff --check` exits 0;
- `git status --short` contains only intentional source/doc changes.

### Task 6: Append Work Log, Commit Documentation, And Report s17

**Files:**
- Modify: `D:\Claude_learn\AGENTS.md`
- Commit if present: `docs/superpowers/plans/2026-07-16-s17-autonomous-agents-verification.md`
- Commit if present: intentional `s17_autonomous_agents/code.py` and `s17_autonomous_agents/README.md` changes from Task 3

**Interfaces:**
- Consumes: upstream parity, static evidence, live evidence, cleanup evidence.
- Produces: updated work log, plan commit, and beginner-friendly completion report.

- [ ] **Step 1: Append a dated s17 section to `D:\Claude_learn\AGENTS.md`**

Use `apply_patch`. Record:

- upstream `FETCH_HEAD` hash and whether local s17 matched after sync;
- known upstream drift found at start and any source sync commit;
- static evidence, including `STATIC_ALL=True`;
- live Lead and teammate tool sequences;
- root and dependent task IDs, owners, and final statuses;
- proof file names and marker content;
- API request boundaries and approximate live duration;
- cleanup result for runner, `.tasks`, `.mailboxes`, `.memory`, `s17_live_artifacts`, cache, and processes;
- s17 purpose and how it differs from s16;
- teaching limitations: no file lock, possible claim race, simplified idle timeout, shared working directory conflict that s18 addresses;
- next recommendation: start `s18_worktree_isolation`.

- [ ] **Step 2: Verify the appended log and final diff**

Run:

```powershell
Get-Content "D:\Claude_learn\AGENTS.md" -Encoding UTF8 -Tail 180
git -c safe.directory='D:/Claude_learn/learn-claude-code-repro/learn-claude-code' diff --check
git -c safe.directory='D:/Claude_learn/learn-claude-code-repro/learn-claude-code' status --short
```

Expected: the log includes all s17 evidence and no secret; the inner repository contains only intentional plan/source/doc changes.

- [ ] **Step 3: Commit the s17 plan document**

If this plan file is uncommitted, run:

```powershell
git -c safe.directory='D:/Claude_learn/learn-claude-code-repro/learn-claude-code' add docs/superpowers/plans/2026-07-16-s17-autonomous-agents-verification.md
git -c safe.directory='D:/Claude_learn/learn-claude-code-repro/learn-claude-code' commit -m "docs: plan s17 autonomous agents verification"
```

If source sync changes remain uncommitted from Task 3, commit those separately with:

```powershell
git -c safe.directory='D:/Claude_learn/learn-claude-code-repro/learn-claude-code' add s17_autonomous_agents/code.py s17_autonomous_agents/README.md
git -c safe.directory='D:/Claude_learn/learn-claude-code-repro/learn-claude-code' commit -m "fix: sync s17 autonomous agent edge cases"
```

Do not stage the outer `D:\Claude_learn\AGENTS.md` from the inner repository.

- [ ] **Step 4: Explain s17 in beginner-friendly Chinese**

The completion response must explain:

- **用途:** s17 lets teammates self-organize by scanning the task board and claiming available work, so Lead no longer assigns every task manually.
- **相对 s16:** s16 adds structured request-response protocols; s17 adds autonomous idle polling and task-board claiming.
- **真实验证:** summarize task creation, dependency blocking/unblocking, owner recording, proof file writing, task completion, and graceful shutdown.
- **成本:** state that static checks used no API tokens and live checks used bounded real model turns.
- **限制:** distinguish teaching behavior from production locking, race-free claiming, full lifecycle management, and worktree isolation.
- **清理:** list all temporary files/directories and confirm they were removed or intentionally preserved.
