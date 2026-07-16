# s18 Worktree Isolation Verification Design

## Goal

Verify that `s18_worktree_isolation` proves the lesson's core idea: autonomous teammates can claim tasks as in s17, but their file operations happen inside task-bound git worktrees instead of the shared repository root. The verification must show that two teammates can write the same filename in separate directories without overwriting each other.

## Scope

This work verifies and, only if necessary, minimally fixes the existing teaching implementation. It does not redesign the worktree model, implement production-grade locking, change branch naming, or extend the lesson toward s19 MCP plugins.

The live test may create two real temporary git worktrees and branches:

- `.worktrees/s18-alice` on branch `wt/s18-alice`;
- `.worktrees/s18-bob` on branch `wt/s18-bob`.

The live test may create a same-named proof file inside each worktree, such as `shared.txt`, to prove directory isolation. It must not create or modify `shared.txt` in the main repository root.

## Verification Strategy

### 1. Upstream parity

Fetch the current `main` branch from `shareAI-lab/learn-claude-code` into `FETCH_HEAD`. Compare local and upstream `s18_worktree_isolation/code.py` and `README.md` after normalizing line endings.

Known initial difference to classify:

- upstream commit `a9cafe9` has a dict-shaped text block fallback in the interactive loop;
- local currently lacks that fallback in `s18_worktree_isolation/code.py`;
- no README content difference was observed during design exploration.

If a real difference affects the lesson or validation, reproduce the behavior before changing local source. Keep any source change narrowly limited and commit it separately from documentation.

### 2. No-API deterministic checks

Use a temporary runner to test worktree mechanics without spending API tokens:

- `validate_worktree_name()` accepts safe names such as `s18-alice`;
- `validate_worktree_name()` rejects empty names, `.`, `..`, names with `/` or `\`, path traversal, spaces, and overlong names;
- `create_worktree()` creates a real directory and a `wt/<name>` branch only after git succeeds;
- `create_worktree(name, task_id)` binds the task's `worktree` field but leaves task `status` as `pending` and `owner` as `None`;
- `bind_task_to_worktree()` writes only the worktree field and does not claim or complete a task;
- `claim_task()` on a worktree-bound task still applies the s17 pending, owner, and dependency rules;
- teammate claim logic sets the teammate cwd to the bound worktree before `write_file`, `read_file`, or `bash`;
- `remove_worktree(name, discard_changes=False)` refuses to delete a worktree with uncommitted changes;
- `remove_worktree(name, discard_changes=True)` removes the worktree and deletes the `wt/<name>` branch;
- `keep_worktree()` records a keep event but preserves the directory and branch;
- `.worktrees/events.jsonl` records only successful lifecycle events.

These checks should create real git worktrees but no API calls. Every temporary worktree must be removed before moving to live mode.

### 3. Bounded live isolation test

Run a real API test with a small controlled board and exactly two teammates.

Lead should:

1. create task `s18 alice isolation`;
2. create task `s18 bob isolation`;
3. create worktree `s18-alice` bound to Alice's task real ID;
4. create worktree `s18-bob` bound to Bob's task real ID;
5. spawn `alice` and `bob`;
6. avoid manually calling `claim_task` or `complete_task`.

Teammates should:

1. auto-claim or explicitly claim only an available task from the board;
2. operate in the task's bound worktree after claiming;
3. write `shared.txt` in their current worktree;
4. write distinct marker text, such as `ALICE_S18` and `BOB_S18`;
5. call `complete_task` for the task they own;
6. send a concise message to Lead or exit through normal idle/shutdown behavior.

Success requires evidence of all of the following:

- Lead created both tasks and both worktrees using the real task IDs;
- binding a task to a worktree did not change `pending` status or assign an owner;
- each task was later claimed by a teammate and completed;
- `s18-alice/shared.txt` exists and contains `ALICE_S18`;
- `s18-bob/shared.txt` exists and contains `BOB_S18`;
- the main repository root does not contain `shared.txt`;
- teammate tool traces show no destructive shell commands;
- default `remove_worktree` refuses to remove changed worktrees;
- forced cleanup removes both worktrees and their `wt/...` branches;
- the live run has fixed request, teammate, and overall timeouts.

### 4. Startup and interaction safety

After any source change, run a no-API startup-and-quit check for `s18_worktree_isolation/code.py`. The interactive loop should print text responses whether the response block is an SDK object or a dict-shaped text block.

## Timeouts and Failure Handling

- Use the existing WSL virtual environment through its absolute Python path.
- Allow for the known cold import delay when loading the Anthropic SDK from the D drive.
- Bound each API request, each teammate wait, and the overall runner.
- Do not rerun the full live test immediately after a failure. First classify the failure as upstream drift, git worktree creation, task binding, cwd switching, model tool selection, mailbox delivery, API timeout, cleanup refusal, or cleanup execution.
- If a runner times out, inspect for the exact s18 runner PID and terminate only that process.
- Use systematic debugging and test-driven development before modifying production source.

## Cleanup and Repository Safety

- Run temporary Python files with `-B` to avoid `__pycache__`.
- Create one temporary runner at `D:\Claude_learn\learn-claude-code-repro\s18_test_runner.py`.
- Create temporary worktrees only under `.worktrees/`.
- Delete temporary task and mailbox files one explicit path at a time.
- Use `remove_worktree(..., discard_changes=True)` or `git worktree remove <exact-path> --force` for worktree directories; do not use recursive filesystem deletion.
- Delete temporary `wt/...` branches only after their worktrees are removed.
- Remove `.tasks`, `.mailboxes`, and `.worktrees` only after confirming each directory is empty.
- Never use recursive deletion or bulk deletion.
- Verify `.env` remains ignored and untracked.
- Finish with no runner, mailbox file, task file, proof file, worktree directory, temporary branch, cache, or s18 process left behind.
- Run `git worktree list`, `git branch --list 'wt/s18-*'`, `git diff --check`, `git status --short`, and an explicit artifact check before reporting completion.

## User-Facing Completion Report

After verification, explain in beginner-friendly Chinese:

- s18's purpose: teammates can work in separate directories, so same-named files do not overwrite each other;
- why s17's autonomous claiming still needed directory isolation;
- how `create_worktree`, `bind_task_to_worktree`, teammate cwd switching, `remove_worktree`, `keep_worktree`, and `events.jsonl` work;
- what the live test proved, including the same-named `shared.txt` files and final task states;
- API cost, git worktree side effects, timeouts, and why the test was bounded;
- teaching limitations, especially lack of task/worktree locking, simplified branch naming, simplified event recovery, and shared git object storage;
- generated artifacts and exact cleanup results.

Append the same operational evidence and the recommendation to start `s19_mcp_plugin` to `D:\Claude_learn\AGENTS.md`.
