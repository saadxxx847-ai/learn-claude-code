# s16 Team Protocols Verification Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Verify current-upstream parity for `s16_team_protocols` and prove with one real Alice teammate that plan approval and graceful shutdown both complete through their structured request-response protocols.

**Architecture:** Keep production code unchanged unless an upstream comparison or a failing deterministic regression proves a real defect. Use one temporary external Python runner with two modes: `static` directly exercises protocol state transitions without API calls, while `live` wraps the existing Anthropic client and message bus to trace real Lead/Alice tool calls and request IDs during one bounded lifecycle. Record final evidence in the outer `AGENTS.md`, then remove every temporary artifact by explicit path.

**Tech Stack:** Python 3.14 in the existing WSL virtual environment, Anthropic-compatible SiliconFlow API, Python `threading`, JSONL mailbox files, Git, PowerShell, WSL.

---

### Task 1: Establish the clean baseline and upstream parity

**Files:**
- Inspect: `s16_team_protocols/code.py`
- Inspect: `s16_team_protocols/README.md`
- Inspect: `.env`
- Inspect: `D:\Claude_learn\AGENTS.md`

**Step 1: Confirm the actual repository root and secret safety**

Run from PowerShell:

```powershell
git rev-parse --show-toplevel
git check-ignore -v .env
git ls-files .env
git status --short
git diff --check
```

Expected:

- repository root is `D:/Claude_learn/learn-claude-code-repro/learn-claude-code`;
- `git check-ignore` identifies the ignore rule for `.env`;
- `git ls-files .env` prints nothing;
- no unexplained source change is present;
- `git diff --check` exits 0.

If `.env` is tracked or not ignored, stop before any live call and fix secret handling first.

**Step 2: Fetch upstream without merging**

Run:

```powershell
git fetch https://github.com/shareAI-lab/learn-claude-code.git main
```

Expected: `FETCH_HEAD` resolves to the current upstream `main`. This operation may require network approval.

**Step 3: Compare s16 after normalizing line endings**

Run:

```powershell
git diff --ignore-space-at-eol --exit-code FETCH_HEAD -- s16_team_protocols/code.py s16_team_protocols/README.md
```

Expected: exit 0 and no content diff.

If a real diff exists, inspect it with:

```powershell
git diff --ignore-space-at-eol FETCH_HEAD -- s16_team_protocols/code.py s16_team_protocols/README.md
```

Do not copy upstream blindly. First make the relevant static runner assertion fail against local code, then use `systematic-debugging` and `test-driven-development`, apply the smallest justified source change, rerun the failing assertion, and commit that source fix separately.

**Step 4: Verify test artifact directories are safe to use**

Run:

```powershell
Get-ChildItem -Force .mailboxes -ErrorAction SilentlyContinue
Get-ChildItem -Force .tasks -ErrorAction SilentlyContinue
Get-ChildItem -Force .memory -ErrorAction SilentlyContinue
Test-Path "D:\Claude_learn\learn-claude-code-repro\s16_test_runner.py"
```

Expected: directories are absent or empty and the runner does not exist. If any directory contains user data, stop and do not consume or delete it.

### Task 2: Add the temporary deterministic and live runner

**Files:**
- Create temporarily: `D:\Claude_learn\learn-claude-code-repro\s16_test_runner.py`
- Test: `s16_team_protocols/code.py`

**Step 1: Create the runner**

Use `apply_patch` to create this complete file:

```python
import importlib.util
import json
import sys
import time
from pathlib import Path
from types import SimpleNamespace


REPO = Path("/mnt/d/Claude_learn/learn-claude-code-repro/learn-claude-code")
MODULE_PATH = REPO / "s16_team_protocols" / "code.py"


def load_module():
    spec = importlib.util.spec_from_file_location("s16_under_test", MODULE_PATH)
    module = importlib.util.module_from_spec(spec)
    sys.modules[spec.name] = module
    spec.loader.exec_module(module)
    return module


def require(condition, label, detail=""):
    if not condition:
        raise AssertionError(f"{label}: {detail}")
    print(f"{label}=True")


def wait_until(predicate, label, timeout=120.0, interval=0.25):
    deadline = time.monotonic() + timeout
    while time.monotonic() < deadline:
        value = predicate()
        if value:
            return value
        time.sleep(interval)
    raise TimeoutError(f"Timed out waiting for {label}")


def peek_mailbox(module, agent):
    path = module.MAILBOX_DIR / f"{agent}.jsonl"
    if not path.exists():
        return []
    return [json.loads(line) for line in path.read_text().splitlines()
            if line.strip()]


class ScriptedMessages:
    def __init__(self):
        self.turn = 0

    def create(self, **kwargs):
        scripted = [
            SimpleNamespace(
                stop_reason="tool_use",
                content=[SimpleNamespace(
                    type="tool_use", id="fake_submit_plan",
                    name="submit_plan",
                    input={"plan": "ALICE_PLAN_S16 deterministic"},
                )],
            ),
            SimpleNamespace(
                stop_reason="end_turn",
                content=[SimpleNamespace(type="text", text="Waiting.")],
            ),
            SimpleNamespace(
                stop_reason="tool_use",
                content=[SimpleNamespace(
                    type="tool_use", id="fake_send_message",
                    name="send_message",
                    input={"to": "lead", "content": "PLAN_APPROVED_S16"},
                )],
            ),
            SimpleNamespace(
                stop_reason="end_turn",
                content=[SimpleNamespace(type="text", text="IDLE_READY_S16")],
            ),
        ]
        if self.turn >= len(scripted):
            raise AssertionError("Unexpected extra scripted model turn")
        response = scripted[self.turn]
        self.turn += 1
        return response


class ScriptedClient:
    def __init__(self):
        self.messages = ScriptedMessages()


def run_static():
    module = load_module()
    module.pending_requests.clear()

    shutdown_id = "req_shutdown_static"
    module.pending_requests[shutdown_id] = module.ProtocolState(
        request_id=shutdown_id,
        type="shutdown",
        sender="lead",
        target="alice",
        status="pending",
        payload="",
    )
    require(module.pending_requests[shutdown_id].status == "pending",
            "STATIC_SHUTDOWN_STARTS_PENDING")

    before = dict(module.pending_requests)
    module.match_response("shutdown_response", "req_unknown_static", True)
    require(module.pending_requests == before, "STATIC_UNKNOWN_ID_IGNORED")

    module.match_response("plan_approval_response", shutdown_id, True)
    require(module.pending_requests[shutdown_id].status == "pending",
            "STATIC_TYPE_MISMATCH_IGNORED")

    module.match_response("shutdown_response", shutdown_id, True)
    require(module.pending_requests[shutdown_id].status == "approved",
            "STATIC_SHUTDOWN_APPROVED")
    module.match_response("shutdown_response", shutdown_id, False)
    require(module.pending_requests[shutdown_id].status == "approved",
            "STATIC_DUPLICATE_IGNORED")

    plan_id = "req_plan_static"
    module.pending_requests[plan_id] = module.ProtocolState(
        request_id=plan_id,
        type="plan_approval",
        sender="alice",
        target="lead",
        status="pending",
        payload="STATIC_PLAN",
    )
    module.match_response("plan_approval_response", plan_id, False)
    require(module.pending_requests[plan_id].status == "rejected",
            "STATIC_PLAN_REJECTED")

    consume_id = "req_consume_static"
    module.pending_requests[consume_id] = module.ProtocolState(
        request_id=consume_id,
        type="shutdown",
        sender="lead",
        target="alice",
        status="pending",
        payload="",
    )
    module.BUS.send(
        "alice", "lead", "Static shutdown response.",
        "shutdown_response",
        {"request_id": consume_id, "approve": True},
    )
    consumed = module.consume_lead_inbox(route_protocol=True)
    require(len(consumed) == 1, "STATIC_UNIFIED_INBOX_CONSUMED")
    require(module.pending_requests[consume_id].status == "approved",
            "STATIC_UNIFIED_INBOX_ROUTED")

    generated = iter(["req_shutdown_generated", "req_plan_generated"])
    original_new_request_id = module.new_request_id
    module.new_request_id = lambda: next(generated)
    try:
        module.run_request_shutdown("alice")
        module._teammate_submit_plan("bob", "STATIC_GENERATED_PLAN")
    finally:
        module.new_request_id = original_new_request_id

    shutdown_state = module.pending_requests["req_shutdown_generated"]
    plan_state = module.pending_requests["req_plan_generated"]
    require(shutdown_state.request_id != plan_state.request_id,
            "STATIC_REQUEST_IDS_DISTINCT")
    require((shutdown_state.type, shutdown_state.sender, shutdown_state.target,
             shutdown_state.status) ==
            ("shutdown", "lead", "alice", "pending"),
            "STATIC_SHUTDOWN_FIELDS")
    require((plan_state.type, plan_state.sender, plan_state.target,
             plan_state.status, plan_state.payload) ==
            ("plan_approval", "bob", "lead", "pending",
             "STATIC_GENERATED_PLAN"),
            "STATIC_PLAN_FIELDS")
    module.BUS.read_inbox("alice")
    module.BUS.read_inbox("lead")

    lead_tools = {tool["name"] for tool in module.TOOLS}
    require({"spawn_teammate", "review_plan", "request_shutdown"}
            <= lead_tools, "STATIC_LEAD_PROTOCOL_TOOLS")

    source = MODULE_PATH.read_text()
    teammate_section = source[
        source.index("def spawn_teammate_thread"):
        source.index("def _teammate_submit_plan")
    ]
    require('"submit_plan"' in teammate_section,
            "STATIC_TEAMMATE_HAS_SUBMIT_PLAN")
    require('"spawn_teammate"' not in teammate_section,
            "STATIC_TEAMMATE_CANNOT_SPAWN")

    module.pending_requests.clear()
    module.active_teammates.clear()
    module.client = ScriptedClient()
    module.spawn_teammate_thread(
        "alice", "deterministic protocol tester", "Run scripted lifecycle.")
    fake_plan_message = wait_until(
        lambda: next((m for m in peek_mailbox(module, "lead")
                      if m.get("type") == "plan_approval_request"), None),
        "scripted plan request", timeout=8.0,
    )
    fake_plan_id = fake_plan_message["metadata"]["request_id"]
    module.consume_lead_inbox(route_protocol=True)
    module.run_review_plan(fake_plan_id, True, "APPROVED_S16")
    wait_until(
        lambda: next((m for m in peek_mailbox(module, "lead")
                      if "PLAN_APPROVED_S16" in m.get("content", "")), None),
        "scripted teammate wake after plan approval", timeout=8.0,
    )
    require("alice" in module.active_teammates,
            "STATIC_IDLE_APPROVAL_WAKES")
    module.consume_lead_inbox(route_protocol=True)
    module.run_request_shutdown("alice")
    fake_shutdown_id = next(
        request_id for request_id, state in module.pending_requests.items()
        if state.type == "shutdown" and state.target == "alice"
    )
    wait_until(lambda: "alice" not in module.active_teammates,
               "scripted graceful shutdown", timeout=8.0)
    module.consume_lead_inbox(route_protocol=True)
    require(module.pending_requests[fake_shutdown_id].status == "approved",
            "STATIC_SCRIPTED_SHUTDOWN_APPROVED")
    print("STATIC_ALL=True")


class TracedMessages:
    def __init__(self, original, calls):
        self.original = original
        self.calls = calls

    def create(self, **kwargs):
        response = self.original.create(**kwargs)
        system = kwargs.get("system", "")
        actor = "alice" if "You are 'alice'" in str(system) else "lead"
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
    module.pending_requests.clear()
    module.active_teammates.clear()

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
    timed_client = module.client.with_options(timeout=75.0)
    module.client = TracedClient(timed_client, calls)

    alice_prompt = (
        "First call submit_plan exactly once with a concise plan containing "
        "ALICE_PLAN_S16. Do not call any other tool until plan approval arrives. "
        "After you receive [Plan approved], call send_message exactly once to "
        "lead with content PLAN_APPROVED_S16, then answer IDLE_READY_S16 and "
        "wait idle. Never call bash, read_file, or write_file."
    )
    history = [{
        "role": "user",
        "content": (
            "Call spawn_teammate exactly once with name alice, role protocol "
            "tester, and the following prompt verbatim. Do not call any other "
            f"tool, then stop.\nALICE PROMPT:\n{alice_prompt}"
        ),
    }]
    context = module.update_context({}, history)
    module.agent_loop(history, context)

    plan_message = wait_until(
        lambda: next((m for m in peek_mailbox(module, "lead")
                      if m.get("type") == "plan_approval_request"), None),
        "Alice plan request",
    )
    plan_id = plan_message["metadata"]["request_id"]
    require(bool(plan_id), "LIVE_PLAN_ID_PRESENT")
    require(module.pending_requests[plan_id].status == "pending",
            "LIVE_PLAN_STARTS_PENDING")
    require("alice" in module.active_teammates,
            "LIVE_ALICE_ACTIVE_BEFORE_APPROVAL")

    inbox = module.consume_lead_inbox(route_protocol=True)
    require(any(m.get("metadata", {}).get("request_id") == plan_id
                for m in inbox), "LIVE_LEAD_RECEIVED_PLAN")
    history.append({
        "role": "user",
        "content": (
            f"[Inbox] Alice submitted plan request {plan_id}: "
            f"{plan_message['content']}\nCall review_plan exactly once with "
            f"request_id {plan_id}, approve true, and feedback APPROVED_S16. "
            "Do not call any other tool, then stop."
        ),
    })
    context = module.update_context(context, history)
    module.agent_loop(history, context)

    require(module.pending_requests[plan_id].status == "approved",
            "LIVE_PLAN_APPROVED")
    plan_response = next(
        (m for m in sent
         if m["type"] == "plan_approval_response"
         and m["metadata"].get("request_id") == plan_id),
        None,
    )
    require(plan_response is not None, "LIVE_PLAN_RESPONSE_SAME_ID")
    require(plan_response["metadata"].get("approve") is True,
            "LIVE_PLAN_RESPONSE_APPROVES")

    approval_message = wait_until(
        lambda: next((m for m in peek_mailbox(module, "lead")
                      if "PLAN_APPROVED_S16" in m.get("content", "")), None),
        "Alice approval acknowledgement",
    )
    require(approval_message["from"] == "alice",
            "LIVE_ALICE_SAW_APPROVAL")
    require("alice" in module.active_teammates,
            "LIVE_ALICE_IDLE_BEFORE_SHUTDOWN")
    module.consume_lead_inbox(route_protocol=True)

    history.append({
        "role": "user",
        "content": (
            "Now call request_shutdown exactly once for teammate alice. "
            "Do not call any other tool, then stop."
        ),
    })
    context = module.update_context(context, history)
    module.agent_loop(history, context)

    shutdown_request = next(
        (m for m in sent if m["type"] == "shutdown_request"
         and m["to"] == "alice"), None,
    )
    require(shutdown_request is not None, "LIVE_SHUTDOWN_REQUEST_SENT")
    shutdown_id = shutdown_request["metadata"]["request_id"]
    require(bool(shutdown_id) and shutdown_id != plan_id,
            "LIVE_PROTOCOL_IDS_DISTINCT")
    require(module.pending_requests[shutdown_id].status == "pending",
            "LIVE_SHUTDOWN_STARTS_PENDING")

    wait_until(lambda: "alice" not in module.active_teammates,
               "Alice graceful exit")
    require("alice" not in module.active_teammates,
            "LIVE_ALICE_EXITED_AFTER_RESPONSE")
    shutdown_inbox = module.consume_lead_inbox(route_protocol=True)
    shutdown_response = next(
        (m for m in shutdown_inbox
         if m.get("type") == "shutdown_response"
         and m.get("metadata", {}).get("request_id") == shutdown_id),
        None,
    )
    require(shutdown_response is not None,
            "LIVE_SHUTDOWN_RESPONSE_SAME_ID")
    require(shutdown_response["metadata"].get("approve") is True,
            "LIVE_SHUTDOWN_RESPONSE_APPROVES")
    require(module.pending_requests[shutdown_id].status == "approved",
            "LIVE_SHUTDOWN_APPROVED")

    lead_tools = [c["tool"] for c in calls if c["actor"] == "lead"]
    alice_tools = [c["tool"] for c in calls if c["actor"] == "alice"]
    require(lead_tools == ["spawn_teammate", "review_plan",
                           "request_shutdown"],
            "LIVE_LEAD_TOOLS_EXACT", lead_tools)
    require(alice_tools == ["submit_plan", "send_message"],
            "LIVE_ALICE_TOOLS_EXACT", alice_tools)
    print(f"LIVE_PLAN_REQUEST_ID={plan_id}")
    print(f"LIVE_SHUTDOWN_REQUEST_ID={shutdown_id}")
    print("LIVE_ALL=True")


if __name__ == "__main__":
    if len(sys.argv) != 2 or sys.argv[1] not in {"static", "live"}:
        raise SystemExit("Usage: s16_test_runner.py static|live")
    if sys.argv[1] == "static":
        run_static()
    else:
        run_live()
```

**Step 2: Parse-check the runner without importing s16 or writing bytecode**

Run:

```powershell
wsl.exe -d Ubuntu -- bash -lc "/mnt/d/Claude_learn/learn-claude-code-repro/wsl-venv/bin/python -B -c \"import ast,pathlib; ast.parse(pathlib.Path('/mnt/d/Claude_learn/learn-claude-code-repro/s16_test_runner.py').read_text()); print('RUNNER_AST_OK=True')\""
```

Expected: `RUNNER_AST_OK=True`, exit 0, and no cache file.

### Task 3: Run the no-API protocol regressions

**Files:**
- Test: `D:\Claude_learn\learn-claude-code-repro\s16_test_runner.py`
- Test: `s16_team_protocols/code.py`

**Step 1: Run static mode once to establish the idle-wake RED regression**

Run:

```powershell
wsl.exe -d Ubuntu -- bash -lc "cd /mnt/d/Claude_learn/learn-claude-code-repro/learn-claude-code && /mnt/d/Claude_learn/learn-claude-code-repro/wsl-venv/bin/python -B /mnt/d/Claude_learn/learn-claude-code-repro/s16_test_runner.py static"
```

The current local and upstream implementation is expected to reach the plan approval response and then fail with:

```text
TimeoutError: Timed out waiting for scripted teammate wake after plan approval
```

This is the required RED evidence: the idle loop appends the plan approval to Alice's messages but never breaks back to an LLM turn. Earlier state-machine assertions should already print `True` before this failure.

**Step 2: Apply the smallest idle-loop wake fix**

Modify only the idle polling block in `s16_team_protocols/code.py`. Add a per-poll flag, set it when a `plan_approval_response` is handled, and break the idle loop so the appended approval message reaches the model:

```python
                    protocol_woke_agent = False
                    for msg in inbox:
                        if msg.get("type") in ("shutdown_request", "plan_approval_response"):
                            should_stop = handle_inbox_message(name, msg, messages)
                            if msg.get("type") == "plan_approval_response":
                                protocol_woke_agent = True
                            if should_stop:
                                shutdown_requested = True
                                break
                        else:
                            non_protocol.append(msg)
                    if shutdown_requested:
                        break
                    if protocol_woke_agent:
                        break  # back to LLM turn with approval/rejection
                    if non_protocol:
                        inbox_json = json.dumps(non_protocol)
                        messages.append({"role": "user",
                            "content": "<inbox>" + inbox_json + "</inbox>"})
                        break  # back to LLM turn with new messages
```

Do not change the protocol schema, add new tools, or introduce a busy loop.

**Step 3: Rerun static mode and require full GREEN evidence**

Run the same static command again.

Expected named evidence includes:

```text
STATIC_SHUTDOWN_STARTS_PENDING=True
STATIC_UNKNOWN_ID_IGNORED=True
STATIC_TYPE_MISMATCH_IGNORED=True
STATIC_SHUTDOWN_APPROVED=True
STATIC_DUPLICATE_IGNORED=True
STATIC_PLAN_REJECTED=True
STATIC_UNIFIED_INBOX_ROUTED=True
STATIC_REQUEST_IDS_DISTINCT=True
STATIC_TEAMMATE_HAS_SUBMIT_PLAN=True
STATIC_TEAMMATE_CANNOT_SPAWN=True
STATIC_IDLE_APPROVAL_WAKES=True
STATIC_SCRIPTED_SHUTDOWN_APPROVED=True
STATIC_ALL=True
```

The fake client spends no API tokens and proves the fix before the real model is involved.

**Step 4: Inspect static artifacts**

Run:

```powershell
Get-ChildItem -Force .mailboxes -ErrorAction SilentlyContinue
Get-ChildItem -Force .tasks -ErrorAction SilentlyContinue
Get-ChildItem -Force .memory -ErrorAction SilentlyContinue
```

Expected: no mailbox JSONL remains. Empty directories created by importing s16 are acceptable until final cleanup. If an assertion fails, keep the failure output, diagnose the protocol state transition before changing source, and rerun only static mode until `STATIC_ALL=True`.

### Task 4: Run the two real protocols in one bounded Alice lifecycle

**Files:**
- Test: `D:\Claude_learn\learn-claude-code-repro\s16_test_runner.py`
- Test: `s16_team_protocols/code.py`
- Read only: `.env`

**Step 1: Run live mode with an overall timeout**

Run from PowerShell with an execution timeout of 420 seconds:

```powershell
wsl.exe -d Ubuntu -- bash -lc "cd /mnt/d/Claude_learn/learn-claude-code-repro/learn-claude-code && /mnt/d/Claude_learn/learn-claude-code-repro/wsl-venv/bin/python -B /mnt/d/Claude_learn/learn-claude-code-repro/s16_test_runner.py live"
```

Expected tool trace:

```text
TRACE_TOOL=lead:spawn_teammate
TRACE_TOOL=alice:submit_plan
TRACE_TOOL=lead:review_plan
TRACE_TOOL=alice:send_message
TRACE_TOOL=lead:request_shutdown
```

Expected protocol evidence includes:

```text
LIVE_PLAN_STARTS_PENDING=True
LIVE_ALICE_ACTIVE_BEFORE_APPROVAL=True
LIVE_PLAN_APPROVED=True
LIVE_PLAN_RESPONSE_SAME_ID=True
LIVE_ALICE_SAW_APPROVAL=True
LIVE_ALICE_IDLE_BEFORE_SHUTDOWN=True
LIVE_SHUTDOWN_STARTS_PENDING=True
LIVE_ALICE_EXITED_AFTER_RESPONSE=True
LIVE_SHUTDOWN_RESPONSE_SAME_ID=True
LIVE_SHUTDOWN_APPROVED=True
LIVE_LEAD_TOOLS_EXACT=True
LIVE_ALICE_TOOLS_EXACT=True
LIVE_ALL=True
```

The two printed request IDs must be non-empty and different. Do not print or inspect the API key.

If live mode fails, do not immediately rerun the whole sequence. Identify the last `TRACE_TOOL` and `TRACE_BUS` line, inspect only the exact remaining s16 process and mailbox paths, and classify the failure as model tool selection, API timeout, mailbox delivery, response matching, idle polling, or thread exit. Use `systematic-debugging` before any production edit.

**Step 2: Confirm there is no lingering s16 process**

Run:

```powershell
wsl.exe -d Ubuntu -- bash -lc "pgrep -af 's16_test_runner.py|s16_team_protocols/code.py' || true"
```

Expected: only the short-lived `pgrep` command itself may appear; no Python runner or s16 agent remains. If a runner remains after an outer timeout, terminate only its exact PID, never use a pattern-wide kill.

### Task 5: Clean up explicit artifacts and verify the repository

**Files:**
- Delete: `D:\Claude_learn\learn-claude-code-repro\s16_test_runner.py`
- Delete if present: exact `D:\Claude_learn\learn-claude-code-repro\__pycache__\s16_test_runner.cpython-314.pyc`
- Remove only if empty: `.mailboxes`
- Remove only if empty: `.tasks`
- Remove only if empty: `.memory`

**Step 1: Enumerate before deleting**

Run:

```powershell
Get-ChildItem -Force "D:\Claude_learn\learn-claude-code-repro\__pycache__" -ErrorAction SilentlyContinue
Get-ChildItem -Force .mailboxes -ErrorAction SilentlyContinue
Get-ChildItem -Force .tasks -ErrorAction SilentlyContinue
Get-ChildItem -Force .memory -ErrorAction SilentlyContinue
```

Expected: only explicitly identified test artifacts or empty directories. Never delete an unexpected file.

**Step 2: Delete the runner one explicit path at a time**

Run only for paths proven to exist:

```powershell
Remove-Item "D:\Claude_learn\learn-claude-code-repro\s16_test_runner.py"
Remove-Item "D:\Claude_learn\learn-claude-code-repro\__pycache__\s16_test_runner.cpython-314.pyc"
```

If the outer `__pycache__` is then empty, remove the empty directory with:

```powershell
Remove-Item "D:\Claude_learn\learn-claude-code-repro\__pycache__"
```

Do not use `-Recurse`.

**Step 3: Remove only empty runtime directories**

After separately proving each directory is empty, run the applicable commands:

```powershell
Remove-Item ".mailboxes"
Remove-Item ".tasks"
Remove-Item ".memory"
```

Do not remove a directory containing any pre-existing or unexpected file.

**Step 4: Run fresh completion verification**

Run:

```powershell
Test-Path "D:\Claude_learn\learn-claude-code-repro\s16_test_runner.py"
Test-Path .mailboxes
Test-Path .tasks
Test-Path .memory
Get-ChildItem -Recurse -Force -Filter "*s16*" "D:\Claude_learn\learn-claude-code-repro" | Select-Object FullName
git check-ignore -v .env
git ls-files .env
git diff --check
git status --short
```

Expected:

- runner and temporary runtime directories report `False` unless a directory pre-existed and was deliberately preserved;
- the recursive listing contains only legitimate chapter/document paths, not a runner, cache, mailbox, or test output;
- `.env` remains ignored and untracked;
- `git diff --check` exits 0;
- repository status contains only intentional documentation/source changes.

### Task 6: Append the work log and report s16's purpose

**Files:**
- Modify: `D:\Claude_learn\AGENTS.md`
- Verify: `docs/superpowers/specs/2026-07-15-s16-team-protocols-verification-design.md`
- Verify: `docs/superpowers/plans/2026-07-15-s16-team-protocols-verification.md`

**Step 1: Append a dated s16 section to the outer work log**

Use `apply_patch`. Record:

- upstream commit/hash and whether s16 matched after line-ending normalization;
- every static `STATIC_*` result;
- exact live Lead and Alice tool sequences;
- plan and shutdown request IDs in redacted-safe form if desired, never the API key;
- protocol states before and after their matching responses;
- evidence that Alice received approval, idled, answered shutdown with the same ID, and exited;
- API call count or approximate model-turn count and timeout boundaries;
- any production source change and its regression proof, or explicitly state none;
- generated files and exact cleanup outcome;
- limitations: plan approval is model-cooperative rather than a code-level tool gate, mailbox writes have no locking, permission bubbling is incomplete, and shutdown always approves in this teaching version;
- next recommendation: begin `s17_autonomous_agents`.

**Step 2: Verify the appended log and final diff**

Run:

```powershell
Get-Content "D:\Claude_learn\AGENTS.md" -Tail 140
git diff --check
git status --short
```

Expected: the log includes all s16 evidence and no secret; the inner repository is clean except intentional plan/design or confirmed source changes.

**Step 3: Commit only intentional inner-repository documentation**

If the plan is the only new inner-repository file at this checkpoint:

```powershell
git add docs/superpowers/plans/2026-07-15-s16-team-protocols-verification.md
git commit -m "docs: plan s16 team protocols verification"
```

If production source changed, commit it separately only after its static and live regressions pass. Do not stage the outer `D:\Claude_learn\AGENTS.md` from the inner repository.

**Step 4: Explain the chapter in beginner-friendly Chinese**

The completion response must explain:

- **用途:** s16 turns loose team messages into traceable handshakes, so a response can be matched to the exact request that caused it.
- **相对 s15:** s15 proves asynchronous teammates and mailboxes; s16 adds typed request/response messages, `ProtocolState`, unique `request_id`, response matching, plan review, and graceful shutdown.
- **真实验证:** describe both plan approval and shutdown sequences and cite the exact observed tool order and state transitions.
- **成本:** state how many bounded model turns occurred and that static checks used no API tokens.
- **限制:** clearly distinguish protocol-level teaching behavior from production-grade gating, locking, permission propagation, and refusal-capable shutdown.
- **清理:** list what was created and confirm each temporary artifact was removed or intentionally preserved.
