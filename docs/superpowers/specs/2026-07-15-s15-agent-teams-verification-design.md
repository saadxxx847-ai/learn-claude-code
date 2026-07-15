# s15 Agent Teams Verification Design

## Goal

Verify that `s15_agent_teams` matches the current upstream lesson and that its team mechanism works end to end: two persistent teammate threads use isolated contexts, communicate through file mailboxes, report independently to Lead, and have their results injected into Lead's history.

## Scope

This work verifies the existing teaching implementation. It does not add new team features, redesign the lesson, or extend the teammate lifecycle beyond the documented ten-round limit.

The live test is read-only. Teammates may use only `read_file` and `send_message`. They must not use `bash`, `write_file`, task tools, cron tools, or destructive operations.

## Verification Strategy

### 1. Upstream parity

Fetch the current `main` branch from `shareAI-lab/learn-claude-code` into `FETCH_HEAD`. Compare the local and upstream `s15_agent_teams/code.py` and `README.md` after normalizing line endings. Report real content differences separately from Windows/WSL line-ending noise.

### 2. No-API MessageBus checks

Run focused checks in an isolated temporary harness:

- send a message from Alice to Bob;
- confirm Bob receives the sender, recipient, content, type, and timestamp fields;
- confirm mailbox reads are destructive and a second read is empty;
- confirm Lead can receive independently identifiable messages from two teammates;
- confirm the teammate registry prevents a second active teammate with the same name;
- confirm teammate tool definitions contain only the documented simplified capabilities.

These checks validate deterministic state and file behavior without spending API tokens.

### 3. Two-teammate live test

Lead must spawn exactly two teammates:

- `alice`, acting as a documentation analyst, reads the relevant part of `s15_agent_teams/README.md` and reports a unique `ALICE_S15` marker plus a short explanation of the team mechanism;
- `bob`, acting as a source auditor, reads the relevant part of `s15_agent_teams/code.py` and reports a unique `BOB_S15` marker plus findings about `MessageBus`, the simplified teammate tools, and the ten-round bound.

Both teammates must send results to `lead` through `send_message`. The harness records tool names and fails if either teammate uses a tool outside `read_file` and `send_message`.

### 4. Lead inbox injection

Wait for both teammate threads with a fixed deadline. Read Lead's mailbox only after both reports are available, inject the two messages into Lead history using the same `[Inbox]` structure as the interactive loop, and run one bounded Lead turn. Lead must produce a final synthesis containing both `ALICE_S15` and `BOB_S15`.

Success requires evidence of all of the following:

- two distinct teammate threads were spawned;
- both teammates completed before the deadline;
- both mailbox reports reached Lead;
- both reports were injected into Lead history;
- Lead's final synthesis used both reports;
- no teammate used a disallowed tool.

## Timeouts and Failure Handling

- Use the existing WSL virtual environment and an absolute Python path to avoid the previously observed `sys.prefix` warning.
- Allow enough startup time for the Anthropic SDK cold import from the D drive.
- Bound each API request and the overall teammate wait. Do not allow an unbounded teammate or Lead loop.
- If the outer runner times out, inspect for the exact s15 runner PID and terminate only that explicit process.
- If any test exposes unexpected behavior, stop implementation changes and use the systematic-debugging workflow to identify the root cause before proposing a fix.

## Cleanup and Repository Safety

- Use `python -B` to prevent `__pycache__` creation.
- Give every temporary runner and mailbox artifact a unique s15 test name.
- Delete files one explicit path at a time.
- Remove `.mailboxes` and `.tasks` only after confirming they are empty, without recursive deletion.
- Verify that `.env` remains ignored and untracked.
- Finish with no runner, mailbox, scheduled-task file, cache, or s15 process left behind.
- Run `git status --short` and `git diff --exit-code` in the inner project repository. Any intentional source fix must have its own reproduction and regression evidence.

## User-Facing Completion Report

After verification, explain in beginner-friendly Chinese:

- what problem s15 solves and what it is useful for;
- how it differs from s14 and from the temporary subagent in s06;
- what `MessageBus`, teammate threads, and Lead inbox injection do;
- what the live test proved;
- the API cost and bounded-loop precautions;
- the teaching implementation's limitations, especially mailbox races, the ten-round lifecycle, and omitted permission bubbling;
- which files were generated and how they were cleaned.

Append the same operational evidence and the next-chapter recommendation to `D:\Claude_learn\AGENTS.md`.
