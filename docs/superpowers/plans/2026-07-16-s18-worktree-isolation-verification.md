# s18 Worktree Isolation Verification Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Verify `s18_worktree_isolation` against the current upstream lesson and prove with real temporary git worktrees that two autonomous teammates can write the same filename in separate bound directories without overwriting each other.

**Architecture:** Keep production code unchanged unless upstream comparison or a failing deterministic check proves a real defect. Use one temporary external Python runner with `static` and `live` modes: static mode exercises validation, worktree creation/binding/removal, event logging, and cwd switching without API calls; live mode wraps the existing client and message bus to trace real Lead/Alice/Bob tool calls while using actual `.worktrees/s18-*` directories. Record evidence in `D:\Claude_learn\AGENTS.md`, then remove every temporary task, mailbox, worktree, branch, and runner by explicit safe operations.

**Tech Stack:** Python 3.14 in the existing WSL virtual environment, Anthropic-compatible SiliconFlow API, Git worktree, Python `threading`, JSON task files, JSONL mailboxes, PowerShell, WSL.

## Global Constraints

- Work in the inner project repository: `D:\Claude_learn\learn-claude-code-repro\learn-claude-code`.
- Do not print or inspect the real API key.
- Compare against upstream `shareAI-lab/learn-claude-code` before deciding whether s18 is complete.
- Prefer real API validation when bounded and meaningful.
- Temporary live worktrees may be created only under `.worktrees/`.
- Temporary branches may use only `wt/s18-alice`, `wt/s18-bob`, or explicit static-test `wt/s18-*` names.
- Delete files one explicit path at a time.
- Remove worktree directories using `remove_worktree(..., discard_changes=True)` or `git worktree remove <exact-path> --force`; never use recursive filesystem deletion for worktrees.
- Remove `.tasks`, `.mailboxes`, and `.worktrees` only after proving each directory is empty.
- Never use recursive deletion or bulk deletion.

---

### Task 1: Establish Clean Baseline And Classify Upstream Drift

**Files:**
- Inspect: `s18_worktree_isolation/code.py`
- Inspect: `s18_worktree_isolation/README.md`
- Inspect: `.env`
- Inspect: `D:\Claude_learn\AGENTS.md`

**Interfaces:**
- Consumes: existing inner Git checkout and upstream `FETCH_HEAD`.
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

`git ls-files .env` prints nothing, `git status --short` is empty, and `git diff --check` exits 0.

- [ ] **Step 2: Fetch upstream without merging**

Run:

```powershell
git -c safe.directory='D:/Claude_learn/learn-claude-code-repro/learn-claude-code' fetch https://github.com/shareAI-lab/learn-claude-code.git main
git -c safe.directory='D:/Claude_learn/learn-claude-code-repro/learn-claude-code' show --oneline -s FETCH_HEAD
```

Expected: `FETCH_HEAD` resolves to current upstream `main`, observed during design as:

```text
a9cafe9 Merge pull request #433 from Bill-Billion/codex/update-env-models
```

- [ ] **Step 3: Compare s18 against upstream**

Run:

```powershell
git -c safe.directory='D:/Claude_learn/learn-claude-code-repro/learn-claude-code' diff --stat FETCH_HEAD -- s18_worktree_isolation/code.py s18_worktree_isolation/README.md
git -c safe.directory='D:/Claude_learn/learn-claude-code-repro/learn-claude-code' diff --ignore-space-at-eol FETCH_HEAD -- s18_worktree_isolation/code.py s18_worktree_isolation/README.md
```

Expected before any sync, based on design exploration:

```text
s18_worktree_isolation/code.py | 2 --
```

The only content diff should be the missing interactive-loop fallback:

```python
            elif isinstance(block, dict) and block.get("type") == "text":
                print(block.get("text", ""))
```

- [ ] **Step 4: Check worktree/task/mailbox baseline**

Run:

```powershell
git -c safe.directory='D:/Claude_learn/learn-claude-code-repro/learn-claude-code' worktree list
git -c safe.directory='D:/Claude_learn/learn-claude-code-repro/learn-claude-code' branch --list 'wt/s18-*'
Get-ChildItem -Force .worktrees -ErrorAction SilentlyContinue
Get-ChildItem -Force .tasks -ErrorAction SilentlyContinue
Get-ChildItem -Force .mailboxes -ErrorAction SilentlyContinue
Get-ChildItem -Force .memory -ErrorAction SilentlyContinue
Test-Path "D:\Claude_learn\learn-claude-code-repro\s18_test_runner.py"
```

Expected:

- worktree list shows only the main checkout;
- no `wt/s18-*` branches exist;
- `.worktrees`, `.tasks`, `.mailboxes`, and `.memory` are absent or empty;
- no existing `s18_test_runner.py` exists.

If any directory contains user data or any `wt/s18-*` branch already exists, stop and inspect before creating test artifacts.

### Task 2: Create The Temporary s18 Runner

**Files:**
- Create temporarily: `D:\Claude_learn\learn-claude-code-repro\s18_test_runner.py`
- Test: `s18_worktree_isolation/code.py`

**Interfaces:**
- Consumes: `s18_worktree_isolation/code.py` functions and module state.
- Produces: `static` and `live` runner modes with named evidence lines and safe cleanup helpers.

- [ ] **Step 1: Create the runner with `apply_patch`**

Use `apply_patch` to create `D:\Claude_learn\learn-claude-code-repro\s18_test_runner.py` with this content:

```python
import importlib.util
import json
import subprocess
import sys
import time
from pathlib import Path


REPO = Path("/mnt/d/Claude_learn/learn-claude-code-repro/learn-claude-code")
MODULE_PATH = REPO / "s18_worktree_isolation" / "code.py"


def load_module():
    spec = importlib.util.spec_from_file_location("s18_under_test", MODULE_PATH)
    module = importlib.util.module_from_spec(spec)
    sys.modules[spec.name] = module
    spec.loader.exec_module(module)
    return module


def require(condition, label, detail=""):
    if not condition:
        raise AssertionError(f"{label}: {detail}")
    print(f"{label}=True")


def run_git(args, cwd=REPO):
    result = subprocess.run(
        ["git"] + args,
        cwd=cwd,
        capture_output=True,
        text=True,
        timeout=60,
    )
    return result.returncode, (result.stdout + result.stderr).strip()


def wait_until(predicate, label, timeout=180.0, interval=0.25):
    deadline = time.monotonic() + timeout
    while time.monotonic() < deadline:
        value = predicate()
        if value:
            return value
        time.sleep(interval)
    raise TimeoutError(f"Timed out waiting for {label}")


def read_json(path):
    return json.loads(path.read_text())


def task_files(module):
    return sorted(module.TASKS_DIR.glob("task_*.json"))


def read_tasks(module):
    return {read_json(path)["id"]: read_json(path) for path in task_files(module)}


def read_events(module):
    events = module.WORKTREES_DIR / "events.jsonl"
    if not events.exists():
        return []
    return [json.loads(line) for line in events.read_text().splitlines()
            if line.strip()]


def peek_mailbox(module, agent):
    path = module.MAILBOX_DIR / f"{agent}.jsonl"
    if not path.exists():
        return []
    return [json.loads(line) for line in path.read_text().splitlines()
            if line.strip()]


def cleanup_worktree_if_present(module, name):
    path = module.WORKTREES_DIR / name
    if path.exists():
        result = module.remove_worktree(name, discard_changes=True)
        print(f"CLEANUP_WORKTREE_{name}={result}")
    run_git(["branch", "-D", f"wt/{name}"])


def assert_branch_absent(name):
    code, output = run_git(["branch", "--list", f"wt/{name}"])
    require(code == 0 and output.strip() == "",
            f"BRANCH_ABSENT_{name.replace('-', '_')}", output)


def clear_runtime(module):
    module.pending_requests.clear()
    module.active_teammates.clear()


def run_static():
    module = load_module()
    clear_runtime(module)
    module.IDLE_POLL_INTERVAL = 1
    module.IDLE_TIMEOUT = 1

    source = MODULE_PATH.read_text()
    require('elif isinstance(block, dict) and block.get("type") == "text"' in source,
            "STATIC_DICT_TEXT_FALLBACK")

    safe_names = ["s18-alice", "S18_Alpha.1", "s18.bob"]
    for name in safe_names:
        require(module.validate_worktree_name(name) is None,
                f"STATIC_VALID_NAME_{name.replace('-', '_').replace('.', '_')}")

    invalid_names = ["", ".", "..", "../bad", "bad/name", "bad\\name",
                     "bad name", "x" * 65]
    for index, name in enumerate(invalid_names):
        require(module.validate_worktree_name(name) is not None,
                f"STATIC_INVALID_NAME_{index}")

    cleanup_worktree_if_present(module, "s18-static-a")
    cleanup_worktree_if_present(module, "s18-static-keep")

    task = module.create_task("s18 static bound task", "bind me")
    create_result = module.create_worktree("s18-static-a", task.id)
    require("created" in create_result, "STATIC_CREATE_WORKTREE_OK",
            create_result)
    wt_path = module.WORKTREES_DIR / "s18-static-a"
    require(wt_path.exists(), "STATIC_WORKTREE_DIR_EXISTS", wt_path)
    branch_code, branch_output = run_git(["branch", "--list", "wt/s18-static-a"])
    require(branch_code == 0 and "wt/s18-static-a" in branch_output,
            "STATIC_WORKTREE_BRANCH_EXISTS", branch_output)

    bound_task = module.load_task(task.id)
    require(bound_task.worktree == "s18-static-a", "STATIC_TASK_BOUND")
    require(bound_task.status == "pending", "STATIC_BIND_LEAVES_PENDING")
    require(bound_task.owner is None, "STATIC_BIND_LEAVES_OWNER_EMPTY")

    claim_result = module.claim_task(task.id, "alice")
    require(claim_result.startswith("Claimed "), "STATIC_CLAIM_BOUND_TASK",
            claim_result)
    claimed_task = module.load_task(task.id)
    require(claimed_task.owner == "alice", "STATIC_BOUND_OWNER_RECORDED")
    require(claimed_task.worktree == "s18-static-a",
            "STATIC_BOUND_WORKTREE_PRESERVED")

    (wt_path / "shared.txt").write_text("STATIC_S18_CHANGE")
    remove_refused = module.remove_worktree("s18-static-a",
                                            discard_changes=False)
    require("has" in remove_refused and "Use discard_changes=true" in remove_refused,
            "STATIC_REMOVE_REFUSES_DIRTY", remove_refused)

    forced = module.remove_worktree("s18-static-a", discard_changes=True)
    require("removed" in forced, "STATIC_REMOVE_FORCE_OK", forced)
    require(not wt_path.exists(), "STATIC_WORKTREE_DIR_REMOVED")
    assert_branch_absent("s18-static-a")

    keep_result = module.create_worktree("s18-static-keep")
    require("created" in keep_result, "STATIC_KEEP_WORKTREE_CREATED",
            keep_result)
    keep_output = module.keep_worktree("s18-static-keep")
    require("kept" in keep_output, "STATIC_KEEP_LOGGED", keep_output)
    require((module.WORKTREES_DIR / "s18-static-keep").exists(),
            "STATIC_KEEP_PRESERVES_DIR")
    module.remove_worktree("s18-static-keep", discard_changes=True)
    assert_branch_absent("s18-static-keep")

    events = read_events(module)
    event_types = [event["type"] for event in events]
    require("create" in event_types, "STATIC_EVENT_CREATE_RECORDED",
            event_types)
    require("remove" in event_types, "STATIC_EVENT_REMOVE_RECORDED",
            event_types)
    require("keep" in event_types, "STATIC_EVENT_KEEP_RECORDED",
            event_types)

    teammate_section = source[
        source.index("def spawn_teammate_thread"):
        source.index("def _teammate_submit_plan")
    ]
    require("wt_ctx" in teammate_section, "STATIC_TEAMMATE_HAS_WT_CONTEXT")
    require("_run_write" in teammate_section and "cwd=_wt_cwd()" in teammate_section,
            "STATIC_TEAMMATE_WRITE_USES_WT_CWD")
    require("_run_bash" in teammate_section and "cwd=_wt_cwd()" in teammate_section,
            "STATIC_TEAMMATE_BASH_USES_WT_CWD")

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
    module.IDLE_POLL_INTERVAL = 1
    module.IDLE_TIMEOUT = 12
    cleanup_worktree_if_present(module, "s18-alice")
    cleanup_worktree_if_present(module, "s18-bob")

    calls = []
    original_send = module.BUS.send

    def traced_send(from_agent, to_agent, content,
                    msg_type="message", metadata=None):
        print(f"TRACE_BUS={from_agent}:{to_agent}:{msg_type}")
        return original_send(from_agent, to_agent, content,
                             msg_type, metadata)

    module.BUS.send = traced_send
    module.client = TracedClient(module.client.with_options(timeout=75.0), calls)

    alice_prompt = (
        "You are alice. Work only from the task board. Claim the task whose "
        "subject contains 'alice isolation'. After claiming it, write file "
        "shared.txt with exact content ALICE_S18 in your current worktree, "
        "then call complete_task for your task. Use only list_tasks, "
        "claim_task, write_file, complete_task, and send_message. Do not use "
        "bash or read_file. Send lead a concise message containing ALICE_S18_DONE."
    )
    bob_prompt = (
        "You are bob. Work only from the task board. Claim the task whose "
        "subject contains 'bob isolation'. After claiming it, write file "
        "shared.txt with exact content BOB_S18 in your current worktree, "
        "then call complete_task for your task. Use only list_tasks, "
        "claim_task, write_file, complete_task, and send_message. Do not use "
        "bash or read_file. Send lead a concise message containing BOB_S18_DONE."
    )

    history = [{
        "role": "user",
        "content": (
            "Create exactly two tasks and exactly two worktrees. "
            "First create task subject 's18 alice isolation'. "
            "Second create task subject 's18 bob isolation'. "
            "After each real task id is returned, call create_worktree "
            "name s18-alice with alice task_id, and create_worktree name "
            "s18-bob with bob task_id. Then spawn alice with this prompt: "
            + alice_prompt + "\nThen spawn bob with this prompt: "
            + bob_prompt + "\nDo not call claim_task or complete_task as Lead. "
            "Do not assign owners manually. Stop after spawning teammates."
        ),
    }]
    context = module.update_context({}, history)
    module.agent_loop(history, context)

    lead_tools = [call["tool"] for call in calls if call["actor"] == "lead"]
    if not lead_tools:
        print("LIVE_HISTORY_LAST=" + repr(history[-1]["content"])[:1200])
    require(lead_tools.count("create_task") == 2, "LIVE_LEAD_CREATED_TWO_TASKS",
            lead_tools)
    require(lead_tools.count("create_worktree") == 2,
            "LIVE_LEAD_CREATED_TWO_WORKTREES", lead_tools)
    require(lead_tools.count("spawn_teammate") == 2, "LIVE_LEAD_SPAWNED_TWO",
            lead_tools)
    require("claim_task" not in lead_tools and "complete_task" not in lead_tools,
            "LIVE_LEAD_DID_NOT_ASSIGN", lead_tools)

    tasks_initial = read_tasks(module)
    alice_task = next((task for task in tasks_initial.values()
                       if task["subject"] == "s18 alice isolation"), None)
    bob_task = next((task for task in tasks_initial.values()
                     if task["subject"] == "s18 bob isolation"), None)
    require(alice_task is not None, "LIVE_ALICE_TASK_EXISTS")
    require(bob_task is not None, "LIVE_BOB_TASK_EXISTS")
    require(alice_task["worktree"] == "s18-alice",
            "LIVE_ALICE_TASK_BOUND", alice_task)
    require(bob_task["worktree"] == "s18-bob",
            "LIVE_BOB_TASK_BOUND", bob_task)
    require(alice_task["status"] == "pending" and alice_task["owner"] is None,
            "LIVE_BIND_LEFT_ALICE_PENDING", alice_task)
    require(bob_task["status"] == "pending" and bob_task["owner"] is None,
            "LIVE_BIND_LEFT_BOB_PENDING", bob_task)

    wait_until(
        lambda: all(task["status"] == "completed"
                    for task in read_tasks(module).values()
                    if task["subject"] in {"s18 alice isolation",
                                           "s18 bob isolation"}),
        "both s18 tasks completed",
        timeout=210.0,
    )
    tasks_final = read_tasks(module)
    alice_final = tasks_final[alice_task["id"]]
    bob_final = tasks_final[bob_task["id"]]
    require(alice_final["status"] == "completed",
            "LIVE_ALICE_TASK_COMPLETED", alice_final)
    require(bob_final["status"] == "completed",
            "LIVE_BOB_TASK_COMPLETED", bob_final)
    require(alice_final["owner"] in {"alice", "bob"},
            "LIVE_ALICE_OWNER_RECORDED", alice_final)
    require(bob_final["owner"] in {"alice", "bob"},
            "LIVE_BOB_OWNER_RECORDED", bob_final)

    alice_shared = module.WORKTREES_DIR / "s18-alice" / "shared.txt"
    bob_shared = module.WORKTREES_DIR / "s18-bob" / "shared.txt"
    root_shared = module.WORKDIR / "shared.txt"
    require(alice_shared.exists(), "LIVE_ALICE_SHARED_EXISTS")
    require(bob_shared.exists(), "LIVE_BOB_SHARED_EXISTS")
    require(alice_shared.read_text().strip() == "ALICE_S18",
            "LIVE_ALICE_SHARED_MARKER", alice_shared.read_text())
    require(bob_shared.read_text().strip() == "BOB_S18",
            "LIVE_BOB_SHARED_MARKER", bob_shared.read_text())
    require(not root_shared.exists(), "LIVE_ROOT_SHARED_ABSENT")

    teammate_tools = [f"{call['actor']}:{call['tool']}" for call in calls
                      if call["actor"] in {"alice", "bob"}]
    forbidden = [entry for entry in teammate_tools
                 if entry.endswith(":bash") or entry.endswith(":read_file")]
    require(not forbidden, "LIVE_NO_FORBIDDEN_TEAMMATE_TOOLS", forbidden)
    require(any(entry.endswith(":claim_task") for entry in teammate_tools),
            "LIVE_TEAMMATE_CLAIMED_TASK", teammate_tools)
    require(any(entry.endswith(":write_file") for entry in teammate_tools),
            "LIVE_TEAMMATE_WROTE_SHARED", teammate_tools)
    require(any(entry.endswith(":complete_task") for entry in teammate_tools),
            "LIVE_TEAMMATE_COMPLETED_TASK", teammate_tools)

    refusal_a = module.remove_worktree("s18-alice", discard_changes=False)
    refusal_b = module.remove_worktree("s18-bob", discard_changes=False)
    require("Use discard_changes=true" in refusal_a,
            "LIVE_REMOVE_REFUSES_ALICE_DIRTY", refusal_a)
    require("Use discard_changes=true" in refusal_b,
            "LIVE_REMOVE_REFUSES_BOB_DIRTY", refusal_b)

    for teammate in list(module.active_teammates):
        module.run_request_shutdown(teammate)
    wait_until(lambda: not module.active_teammates,
               "teammates graceful shutdown", timeout=60.0)
    module.consume_lead_inbox(route_protocol=True)
    require(not module.active_teammates, "LIVE_TEAMMATES_STOPPED")

    forced_a = module.remove_worktree("s18-alice", discard_changes=True)
    forced_b = module.remove_worktree("s18-bob", discard_changes=True)
    require("removed" in forced_a, "LIVE_FORCE_REMOVE_ALICE", forced_a)
    require("removed" in forced_b, "LIVE_FORCE_REMOVE_BOB", forced_b)
    require(not (module.WORKTREES_DIR / "s18-alice").exists(),
            "LIVE_ALICE_WORKTREE_REMOVED")
    require(not (module.WORKTREES_DIR / "s18-bob").exists(),
            "LIVE_BOB_WORKTREE_REMOVED")
    assert_branch_absent("s18-alice")
    assert_branch_absent("s18-bob")

    print("LIVE_LEAD_TOOLS=" + ",".join(lead_tools))
    print("LIVE_TEAMMATE_TOOLS=" + ",".join(teammate_tools))
    print("LIVE_ALICE_OWNER=" + str(alice_final["owner"]))
    print("LIVE_BOB_OWNER=" + str(bob_final["owner"]))
    print("LIVE_ALL=True")


if __name__ == "__main__":
    if len(sys.argv) != 2 or sys.argv[1] not in {"static", "live"}:
        raise SystemExit("Usage: s18_test_runner.py static|live")
    if sys.argv[1] == "static":
        run_static()
    else:
        run_live()
```

- [ ] **Step 2: Parse-check the runner without importing s18**

Run:

```powershell
wsl.exe -d Ubuntu -- /mnt/d/Claude_learn/learn-claude-code-repro/wsl-venv/bin/python -B -c "import ast,pathlib; ast.parse(pathlib.Path('/mnt/d/Claude_learn/learn-claude-code-repro/s18_test_runner.py').read_text()); print('RUNNER_AST_OK=True')"
```

Expected:

```text
RUNNER_AST_OK=True
```

No `__pycache__` file should be created.

### Task 3: Run Static Regressions And Apply Minimal Upstream Sync If Needed

**Files:**
- Test: `D:\Claude_learn\learn-claude-code-repro\s18_test_runner.py`
- Modify if justified: `s18_worktree_isolation/code.py`

**Interfaces:**
- Consumes: static runner from Task 2.
- Produces: `STATIC_ALL=True`, and possibly a small source sync commit.

- [ ] **Step 1: Run static mode to get RED evidence for known drift**

Run:

```powershell
wsl.exe -d Ubuntu -- /mnt/d/Claude_learn/learn-claude-code-repro/wsl-venv/bin/python -B /mnt/d/Claude_learn/learn-claude-code-repro/s18_test_runner.py static
```

Expected before upstream sync, if local still lacks the design-observed fallback:

```text
AssertionError: STATIC_DICT_TEXT_FALLBACK
```

If `STATIC_DICT_TEXT_FALLBACK=True` already passes, skip Step 2 and continue to Step 3.

- [ ] **Step 2: Apply the upstream dict text fallback**

Use `apply_patch` to change the interactive printing block in `s18_worktree_isolation/code.py` to:

```python
        for block in history[-1]["content"]:
            if getattr(block, "type", None) == "text":
                print(block.text)
            elif isinstance(block, dict) and block.get("type") == "text":
                print(block.get("text", ""))
```

Do not change worktree logic, task semantics, tool schemas, branch naming, or cleanup behavior.

- [ ] **Step 3: Rerun static mode and require full GREEN evidence**

Run:

```powershell
wsl.exe -d Ubuntu -- /mnt/d/Claude_learn/learn-claude-code-repro/wsl-venv/bin/python -B /mnt/d/Claude_learn/learn-claude-code-repro/s18_test_runner.py static
```

Expected named evidence includes:

```text
STATIC_DICT_TEXT_FALLBACK=True
STATIC_VALID_NAME_s18_alice=True
STATIC_INVALID_NAME_0=True
STATIC_CREATE_WORKTREE_OK=True
STATIC_WORKTREE_DIR_EXISTS=True
STATIC_WORKTREE_BRANCH_EXISTS=True
STATIC_TASK_BOUND=True
STATIC_BIND_LEAVES_PENDING=True
STATIC_BIND_LEAVES_OWNER_EMPTY=True
STATIC_CLAIM_BOUND_TASK=True
STATIC_BOUND_OWNER_RECORDED=True
STATIC_BOUND_WORKTREE_PRESERVED=True
STATIC_REMOVE_REFUSES_DIRTY=True
STATIC_REMOVE_FORCE_OK=True
STATIC_WORKTREE_DIR_REMOVED=True
STATIC_KEEP_WORKTREE_CREATED=True
STATIC_KEEP_LOGGED=True
STATIC_KEEP_PRESERVES_DIR=True
STATIC_EVENT_CREATE_RECORDED=True
STATIC_EVENT_REMOVE_RECORDED=True
STATIC_EVENT_KEEP_RECORDED=True
STATIC_TEAMMATE_HAS_WT_CONTEXT=True
STATIC_TEAMMATE_WRITE_USES_WT_CWD=True
STATIC_TEAMMATE_BASH_USES_WT_CWD=True
STATIC_ALL=True
```

- [ ] **Step 4: Verify upstream parity after any source sync**

Run:

```powershell
git -c safe.directory='D:/Claude_learn/learn-claude-code-repro/learn-claude-code' diff --ignore-space-at-eol FETCH_HEAD -- s18_worktree_isolation/code.py s18_worktree_isolation/README.md
```

Expected: no output after syncing the known fallback.

- [ ] **Step 5: Commit source sync separately if production files changed**

Run:

```powershell
git -c safe.directory='D:/Claude_learn/learn-claude-code-repro/learn-claude-code' diff --check
git -c safe.directory='D:/Claude_learn/learn-claude-code-repro/learn-claude-code' status --short
```

If only `s18_worktree_isolation/code.py` changed intentionally, commit it:

```powershell
git -c safe.directory='D:/Claude_learn/learn-claude-code-repro/learn-claude-code' add s18_worktree_isolation/code.py
git -c safe.directory='D:/Claude_learn/learn-claude-code-repro/learn-claude-code' commit -m "fix: sync s18 interactive text fallback"
```

Do not include the temporary runner or outer `AGENTS.md` in this commit.

### Task 4: Run The Bounded Live Worktree Isolation Test

**Files:**
- Test: `D:\Claude_learn\learn-claude-code-repro\s18_test_runner.py`
- Test: `s18_worktree_isolation/code.py`
- Creates temporarily: `.worktrees/s18-alice/shared.txt`
- Creates temporarily: `.worktrees/s18-bob/shared.txt`
- Creates temporarily: `.tasks/task_*.json`
- Creates temporarily: `.mailboxes/*.jsonl`
- Creates temporarily: branches `wt/s18-alice` and `wt/s18-bob`

**Interfaces:**
- Consumes: static GREEN state from Task 3.
- Produces: `LIVE_ALL=True`, final task JSON state, worktree proof files, cleanup refusal evidence, and forced cleanup evidence.

- [ ] **Step 1: Run live mode with an overall timeout**

Run from PowerShell with a command timeout of 480 seconds:

```powershell
wsl.exe -d Ubuntu -- /mnt/d/Claude_learn/learn-claude-code-repro/wsl-venv/bin/python -B /mnt/d/Claude_learn/learn-claude-code-repro/s18_test_runner.py live
```

Expected evidence includes:

```text
LIVE_LEAD_CREATED_TWO_TASKS=True
LIVE_LEAD_CREATED_TWO_WORKTREES=True
LIVE_LEAD_SPAWNED_TWO=True
LIVE_LEAD_DID_NOT_ASSIGN=True
LIVE_ALICE_TASK_EXISTS=True
LIVE_BOB_TASK_EXISTS=True
LIVE_ALICE_TASK_BOUND=True
LIVE_BOB_TASK_BOUND=True
LIVE_BIND_LEFT_ALICE_PENDING=True
LIVE_BIND_LEFT_BOB_PENDING=True
LIVE_ALICE_TASK_COMPLETED=True
LIVE_BOB_TASK_COMPLETED=True
LIVE_ALICE_OWNER_RECORDED=True
LIVE_BOB_OWNER_RECORDED=True
LIVE_ALICE_SHARED_EXISTS=True
LIVE_BOB_SHARED_EXISTS=True
LIVE_ALICE_SHARED_MARKER=True
LIVE_BOB_SHARED_MARKER=True
LIVE_ROOT_SHARED_ABSENT=True
LIVE_NO_FORBIDDEN_TEAMMATE_TOOLS=True
LIVE_TEAMMATE_CLAIMED_TASK=True
LIVE_TEAMMATE_WROTE_SHARED=True
LIVE_TEAMMATE_COMPLETED_TASK=True
LIVE_REMOVE_REFUSES_ALICE_DIRTY=True
LIVE_REMOVE_REFUSES_BOB_DIRTY=True
LIVE_TEAMMATES_STOPPED=True
LIVE_FORCE_REMOVE_ALICE=True
LIVE_FORCE_REMOVE_BOB=True
LIVE_ALICE_WORKTREE_REMOVED=True
LIVE_BOB_WORKTREE_REMOVED=True
BRANCH_ABSENT_s18_alice=True
BRANCH_ABSENT_s18_bob=True
LIVE_ALL=True
```

Also record:

```text
LIVE_LEAD_TOOLS=...
LIVE_TEAMMATE_TOOLS=...
LIVE_ALICE_OWNER=...
LIVE_BOB_OWNER=...
```

If live mode fails, do not immediately rerun. Use the last `TRACE_TOOL`, `TRACE_BUS`, task JSON state, worktree list, and branch list to classify the failure.

- [ ] **Step 2: Confirm no lingering s18 process**

Run:

```powershell
wsl.exe -d Ubuntu -- pgrep -af s18_test_runner.py
wsl.exe -d Ubuntu -- pgrep -af s18_worktree_isolation/code.py
```

Expected: no matching Python process remains. If a runner remains after an outer timeout, terminate only its exact PID.

- [ ] **Step 3: Inspect live artifacts before cleanup**

Run:

```powershell
git -c safe.directory='D:/Claude_learn/learn-claude-code-repro/learn-claude-code' worktree list
git -c safe.directory='D:/Claude_learn/learn-claude-code-repro/learn-claude-code' branch --list 'wt/s18-*'
Get-ChildItem -Force .worktrees -ErrorAction SilentlyContinue
Get-ChildItem -Force .tasks -ErrorAction SilentlyContinue
Get-ChildItem -Force .mailboxes -ErrorAction SilentlyContinue
```

Expected after successful runner cleanup: no `s18-alice` or `s18-bob` worktree directories and no `wt/s18-*` branches remain. `.tasks` and `.mailboxes` may still contain task/mailbox files for explicit cleanup.

### Task 5: Run Startup Check, Clean Up, And Verify Repository

**Files:**
- Delete: `D:\Claude_learn\learn-claude-code-repro\s18_test_runner.py`
- Delete if present: exact generated files under `.tasks`
- Delete if present: exact generated files under `.mailboxes`
- Delete if present: `.worktrees/events.jsonl`
- Remove only if empty: `.tasks`
- Remove only if empty: `.mailboxes`
- Remove only if empty: `.memory`
- Remove only if empty: `.worktrees`

**Interfaces:**
- Consumes: static and live evidence.
- Produces: clean workspace and final verification evidence.

- [ ] **Step 1: Run no-API startup-and-quit**

Run:

```powershell
wsl.exe -d Ubuntu --% bash -lc "cd /mnt/d/Claude_learn/learn-claude-code-repro/learn-claude-code && echo q | timeout 120s /mnt/d/Claude_learn/learn-claude-code-repro/wsl-venv/bin/python -B s18_worktree_isolation/code.py; echo EXIT=$?"
```

Expected:

```text
s18: worktree isolation
s18 >>
EXIT=0
```

- [ ] **Step 2: Enumerate exact artifacts**

Run:

```powershell
Get-ChildItem -Force "D:\Claude_learn\learn-claude-code-repro" -Filter "s18_test_runner.py" -ErrorAction SilentlyContinue
Get-ChildItem -Force .tasks -ErrorAction SilentlyContinue
Get-ChildItem -Force .mailboxes -ErrorAction SilentlyContinue
Get-ChildItem -Force .memory -ErrorAction SilentlyContinue
Get-ChildItem -Force .worktrees -ErrorAction SilentlyContinue
git -c safe.directory='D:/Claude_learn/learn-claude-code-repro/learn-claude-code' worktree list
git -c safe.directory='D:/Claude_learn/learn-claude-code-repro/learn-claude-code' branch --list 'wt/s18-*'
```

Expected: only explicit s18 runner artifacts, task files, mailbox files, or `.worktrees/events.jsonl`. Do not delete unexpected files.

- [ ] **Step 3: Delete files one explicit path at a time**

Run only for paths proven to exist. Example commands:

```powershell
Remove-Item "D:\Claude_learn\learn-claude-code-repro\s18_test_runner.py"
Remove-Item ".tasks\task_1700000000_0001.json"
Remove-Item ".tasks\task_1700000000_0002.json"
Remove-Item ".mailboxes\lead.jsonl"
Remove-Item ".mailboxes\alice.jsonl"
Remove-Item ".mailboxes\bob.jsonl"
Remove-Item ".worktrees\events.jsonl"
```

Use actual filenames from Step 2. Do not use wildcards. Do not use `Remove-Item -Recurse`.

- [ ] **Step 4: Remove only empty runtime directories**

After proving each directory is empty with `Get-ChildItem -Force`, run applicable commands:

```powershell
Remove-Item ".tasks"
Remove-Item ".mailboxes"
Remove-Item ".memory"
Remove-Item ".worktrees"
```

Skip any directory that contains an unexpected file.

- [ ] **Step 5: Run final cleanliness checks**

Run:

```powershell
Test-Path "D:\Claude_learn\learn-claude-code-repro\s18_test_runner.py"
Test-Path .tasks
Test-Path .mailboxes
Test-Path .memory
Test-Path .worktrees
Test-Path shared.txt
wsl.exe -d Ubuntu -- pgrep -af s18_test_runner.py
wsl.exe -d Ubuntu -- pgrep -af s18_worktree_isolation/code.py
git -c safe.directory='D:/Claude_learn/learn-claude-code-repro/learn-claude-code' worktree list
git -c safe.directory='D:/Claude_learn/learn-claude-code-repro/learn-claude-code' branch --list 'wt/s18-*'
git -c safe.directory='D:/Claude_learn/learn-claude-code-repro/learn-claude-code' check-ignore -v .env
git -c safe.directory='D:/Claude_learn/learn-claude-code-repro/learn-claude-code' ls-files .env
git -c safe.directory='D:/Claude_learn/learn-claude-code-repro/learn-claude-code' diff --check
git -c safe.directory='D:/Claude_learn/learn-claude-code-repro/learn-claude-code' status --short
```

Expected:

- runner and runtime artifact paths report `False`;
- no root `shared.txt` exists;
- no s18 Python process remains;
- `git worktree list` shows only the main checkout;
- `git branch --list 'wt/s18-*'` prints nothing;
- `.env` remains ignored and untracked;
- `git diff --check` exits 0;
- `git status --short` contains only intentional source/doc changes.

### Task 6: Append Work Log, Commit Documentation, And Report s18

**Files:**
- Modify: `D:\Claude_learn\AGENTS.md`
- Commit if present: `docs/superpowers/plans/2026-07-16-s18-worktree-isolation-verification.md`
- Commit if present: intentional `s18_worktree_isolation/code.py` changes from Task 3

**Interfaces:**
- Consumes: upstream parity, static evidence, live evidence, cleanup evidence.
- Produces: updated work log, plan commit, and beginner-friendly completion report.

- [ ] **Step 1: Append a dated s18 section to `D:\Claude_learn\AGENTS.md`**

Use `apply_patch`. Record:

- upstream `FETCH_HEAD` hash and whether local s18 matched after sync;
- known upstream drift found at start and any source sync commit;
- static evidence, including `STATIC_ALL=True`;
- live Lead and teammate tool sequences;
- task IDs, worktree bindings, owners, and final statuses;
- proof file paths and marker content before cleanup;
- default cleanup refusal evidence for dirty worktrees;
- forced cleanup evidence for worktrees and `wt/s18-*` branches;
- API request boundaries and approximate live duration;
- cleanup result for runner, `.tasks`, `.mailboxes`, `.memory`, `.worktrees`, branches, caches, and processes;
- s18 purpose and how it differs from s17;
- teaching limitations: no task/worktree locking, simplified branch naming, simplified event recovery, and shared git object storage;
- next recommendation: begin `s19_mcp_plugin`.

- [ ] **Step 2: Verify the appended log and final diff**

Run:

```powershell
Get-Content "D:\Claude_learn\AGENTS.md" -Encoding UTF8 -Tail 190
git -c safe.directory='D:/Claude_learn/learn-claude-code-repro/learn-claude-code' diff --check
git -c safe.directory='D:/Claude_learn/learn-claude-code-repro/learn-claude-code' status --short
```

Expected: the log includes all s18 evidence and no secret; the inner repository contains only intentional plan/source/doc changes.

- [ ] **Step 3: Commit the s18 plan document**

If this plan file is uncommitted, run:

```powershell
git -c safe.directory='D:/Claude_learn/learn-claude-code-repro/learn-claude-code' add docs/superpowers/plans/2026-07-16-s18-worktree-isolation-verification.md
git -c safe.directory='D:/Claude_learn/learn-claude-code-repro/learn-claude-code' commit -m "docs: plan s18 worktree isolation verification"
```

If source sync changes remain uncommitted from Task 3, commit those separately with:

```powershell
git -c safe.directory='D:/Claude_learn/learn-claude-code-repro/learn-claude-code' add s18_worktree_isolation/code.py
git -c safe.directory='D:/Claude_learn/learn-claude-code-repro/learn-claude-code' commit -m "fix: sync s18 interactive text fallback"
```

Do not stage the outer `D:\Claude_learn\AGENTS.md` from the inner repository.

- [ ] **Step 4: Explain s18 in beginner-friendly Chinese**

The completion response must explain:

- **用途:** s18 gives teammates separate work directories so same-named files do not overwrite each other.
- **相对 s17:** s17 proves autonomous task claiming; s18 binds tasks to git worktrees so execution happens in isolated directories.
- **真实验证:** summarize task creation, worktree creation, task binding, teammate claiming, same-name `shared.txt` writes, dirty-worktree cleanup refusal, forced cleanup, and final task states.
- **成本:** state that static checks used no API tokens and live checks used bounded real model turns.
- **限制:** distinguish teaching behavior from production file locking, atomic worktree assignment, robust recovery, and full merge/review workflows.
- **清理:** list all temporary files/directories/branches and confirm they were removed or intentionally preserved.
