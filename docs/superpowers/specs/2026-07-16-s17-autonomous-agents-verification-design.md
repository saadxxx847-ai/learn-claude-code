# s17 Autonomous Agents Verification Design

## Goal

Verify that `s17_autonomous_agents` proves the lesson's core idea: teammates no longer wait for Lead to assign every task. They enter an idle loop, scan the shared task board, auto-claim work whose dependencies are satisfied, complete it, and keep listening for inbox or shutdown messages.

## Scope

This work verifies and, only if necessary, minimally fixes the existing teaching implementation. It does not redesign the autonomous-agent model, add production-grade file locking, or extend the lesson toward s18 worktree isolation.

The live test may write one small temporary proof file per teammate in a dedicated `s17_live_artifacts/` directory. These files are evidence that a teammate performed real work after auto-claiming a task. They must not touch source files, `.env`, dependency files, or unrelated project state.

## Verification Strategy

### 1. Upstream parity

Fetch the current `main` branch from `shareAI-lab/learn-claude-code` into `FETCH_HEAD`. Compare local and upstream `s17_autonomous_agents/code.py` and `README.md` after normalizing line endings.

Known initial difference to classify:

- upstream commit `a9cafe9` contains `cbb3bd8`, which removes the duplicate `idle_poll` name parameter;
- upstream also contains `4e594bb`, which prints dict-shaped text blocks in the interactive loop;
- local currently keeps the older four-argument `idle_poll(agent_name, messages, name, role)` signature and lacks that dict text fallback.

If a real difference affects the lesson or validation, reproduce the behavior before changing local source. Keep any source change narrowly limited and commit it separately from documentation.

### 2. No-API deterministic checks

Use a temporary runner to test the task board and idle mechanics without spending API tokens:

- `scan_unclaimed_tasks()` returns only pending, unowned tasks whose `blockedBy` dependencies are completed;
- a pending task with an owner is ignored;
- a blocked task becomes visible only after its dependency is completed;
- `claim_task()` rejects already-owned, non-pending, missing-dependency, and unfinished-dependency tasks;
- successful `claim_task()` records the teammate owner and moves status to `in_progress`;
- `complete_task()` moves an in-progress task to `completed` and reports newly unblocked work;
- teammate tools include `list_tasks`, `claim_task`, and `complete_task`, while teammates still cannot spawn teammates;
- `idle_poll()` can auto-claim an available task and inject an `<auto-claimed>` message;
- `idle_poll()` handles an idle-phase `shutdown_request` by sending a matching `shutdown_response`;
- `consume_lead_inbox(route_protocol=True)` routes protocol responses before returning messages to Lead.

To keep these checks fast, the runner may temporarily set `IDLE_POLL_INTERVAL` and `IDLE_TIMEOUT` to small values after importing the module.

### 3. Bounded live autonomous test

Run a real API test with a small controlled board and at most two teammates.

Lead should:

1. create a root task, such as `s17 live root`;
2. create one dependent task blocked by the root task's real ID;
3. spawn `alice` and optionally `bob` as autonomous teammates;
4. avoid manually assigning tasks to specific teammates.

Teammates should:

1. wait for idle auto-claim or call the task tools only after seeing the board;
2. write a tiny proof file under `s17_live_artifacts/`, for example `alice-root.txt`;
3. call `complete_task` for the task they own;
4. allow the dependent task to become claimable only after the root task is completed;
5. send a concise result message to Lead or exit through the normal idle/shutdown path.

Success requires evidence of all of the following:

- Lead creates tasks and spawns teammates but does not directly assign a task owner;
- at least one teammate claims work through `claim_task` or the idle auto-claim path;
- the first task becomes `completed`;
- the dependent task is not claimable before the dependency completes and is claimable afterward;
- each completed task has a real owner recorded in its JSON file;
- the temporary proof file exists with the expected marker text before cleanup;
- no teammate uses disallowed paths or destructive commands;
- the live run has fixed request, teammate, and overall timeouts.

### 4. Startup and interaction safety

After any source change, run a no-API startup-and-quit check for `s17_autonomous_agents/code.py`. The interactive loop should print text responses whether the response block is an SDK object or a dict-shaped text block.

## Timeouts and Failure Handling

- Use the existing WSL virtual environment through its absolute Python path.
- Allow for the known cold import delay when loading the Anthropic SDK from the D drive.
- Bound each API request, each teammate wait, and the overall runner.
- Do not rerun the full live test immediately after a failure. First classify the failure as upstream drift, task-board logic, idle polling, model tool selection, mailbox delivery, dependency unlocking, API timeout, or cleanup.
- If a runner times out, inspect for the exact s17 runner PID and terminate only that process.
- Use systematic debugging and test-driven development before modifying production source.

## Cleanup and Repository Safety

- Run temporary Python files with `-B` to avoid `__pycache__`.
- Create one temporary runner at `D:\Claude_learn\learn-claude-code-repro\s17_test_runner.py`.
- Create live proof files only under `s17_live_artifacts/`.
- Delete temporary files one explicit path at a time.
- Remove `.tasks`, `.mailboxes`, `.memory`, and `s17_live_artifacts` only after confirming each directory is empty.
- Never use recursive deletion or bulk deletion.
- Verify `.env` remains ignored and untracked.
- Finish with no runner, mailbox file, task file, proof file, cache, or s17 process left behind.
- Run `git diff --check`, `git status --short`, and an explicit artifact check before reporting completion.

## User-Facing Completion Report

After verification, explain in beginner-friendly Chinese:

- s17's purpose: teammates can self-organize by scanning the task board and claiming available work;
- how s17 differs from s16's request-response protocols and manual coordination;
- how `idle_poll`, `scan_unclaimed_tasks`, `claim_task`, dependency unlocking, and owner checks work;
- what the live test proved, including the proof file and final task states;
- API cost, timeouts, and why the test was bounded;
- teaching limitations, especially lack of file locks, possible race conditions, simplified idle timeout, and shared working directory conflicts that s18 addresses;
- generated artifacts and exact cleanup results.

Append the same operational evidence and the recommendation to start `s18_worktree_isolation` to `D:\Claude_learn\AGENTS.md`.
