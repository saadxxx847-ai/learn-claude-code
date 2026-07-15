# s16 Team Protocols Verification Design

## Goal

Verify that `s16_team_protocols` matches the current upstream lesson and that one real teammate can complete both structured protocols in sequence: submit a plan, receive Lead approval while idle, then acknowledge a graceful shutdown request and exit.

## Scope

This work verifies the existing teaching implementation. It does not add new protocol types, implement permission gating, or extend the lesson toward s17 autonomous task claiming.

The live test is side-effect free. Alice may use only `submit_plan` and `send_message`. Lead may use only `spawn_teammate`, `review_plan`, and `request_shutdown`. Neither actor may use shell, file, task, cron, or other unrelated tools.

## Verification Strategy

### 1. Upstream parity

Fetch the current `main` branch from `shareAI-lab/learn-claude-code` into `FETCH_HEAD`. Compare local and upstream `s16_team_protocols/code.py` and `README.md` after normalizing line endings. If a real content difference exists, reproduce the affected behavior before changing local source and keep any fix limited to the confirmed gap.

### 2. No-API protocol state checks

Use a temporary external runner to verify deterministic protocol behavior:

- a new shutdown or plan request starts in `pending`;
- the correct response type and request ID move a pending request to `approved` or `rejected`;
- an unknown request ID changes nothing;
- a response type that does not match the request type is ignored;
- a duplicate response cannot change an already resolved state;
- `consume_lead_inbox(route_protocol=True)` routes response messages through `match_response` before returning inbox contents;
- shutdown and plan approval requests receive distinct request IDs and preserve their sender and target fields;
- Lead and teammate tool catalogs contain the documented protocol tools and do not allow teammates to spawn additional teammates.

These checks spend no API tokens and isolate state-machine defects from model behavior.

### 3. Sequential live protocol test

Run one real teammate named `alice` through one continuous lifecycle.

#### Plan approval phase

1. Lead calls `spawn_teammate` exactly once.
2. Alice calls `submit_plan` exactly once with a concise plan containing `ALICE_PLAN_S16`, then waits in the idle loop.
3. The runner reads Lead's `plan_approval_request`, captures its real `request_id`, and injects the structured message into Lead history.
4. Lead calls `review_plan` exactly once with that request ID, `approve=true`, and feedback containing `APPROVED_S16`.
5. Alice's idle loop consumes the corresponding `plan_approval_response`. Alice then calls `send_message` exactly once with `PLAN_APPROVED_S16` and returns to idle.

#### Graceful shutdown phase

6. Lead calls `request_shutdown` exactly once for Alice.
7. The runner records the shutdown request's real ID and waits for Alice's idle loop to receive it.
8. Alice replies with `shutdown_response` carrying the same request ID and exits her thread.
9. Lead consumes the response through `consume_lead_inbox(route_protocol=True)`. The shutdown `ProtocolState` must become `approved`, and Alice must disappear from `active_teammates`.

Success requires evidence of all of the following:

- Lead tool calls are exactly `spawn_teammate`, `review_plan`, and `request_shutdown` in protocol order;
- Alice tool calls are exactly `submit_plan` and `send_message`;
- plan and shutdown request IDs are non-empty and distinct;
- plan state is approved and Alice visibly receives that approval;
- shutdown response reuses the shutdown request ID;
- shutdown state is approved;
- Alice exits only after the shutdown handshake;
- no disallowed tool is called.

## Timeouts and Failure Handling

- Use the existing WSL virtual environment through its absolute Python path.
- Allow enough startup time for the known Anthropic SDK cold import from the D drive.
- Set a per-request API timeout, a deadline for each protocol phase, and an overall process timeout.
- Do not retry the entire live sequence after a failure until logs identify whether the failure occurred in Lead tool selection, Alice's model turn, mailbox delivery, response matching, idle polling, or thread shutdown.
- If the outer runner times out, inspect for the exact s16 runner PID and terminate only that process.
- Apply the systematic-debugging and test-driven-development workflows before changing production source.

## Cleanup and Repository Safety

- Run temporary Python files with `-B` to prevent `__pycache__` creation.
- Give every runner and mailbox artifact a unique s16 test name.
- Delete files one explicit path at a time.
- Remove `.mailboxes` and `.tasks` only after confirming each directory is empty, without recursive deletion.
- Verify `.env` remains ignored and untracked.
- Finish with no runner, mailbox, task file, scheduled-task file, cache, or s16 process left behind.
- Run `git status --short` and `git diff --check` in the inner repository. Any intentional s16 source change must be verified against upstream and committed separately from documentation.

## User-Facing Completion Report

After verification, explain in beginner-friendly Chinese:

- s16's purpose: replace loose team messages with traceable request-response handshakes;
- how s16 differs from s15's unstructured mailbox communication;
- how `ProtocolState`, `request_id`, message dispatch, response matching, and the idle loop work;
- what the real plan approval and graceful shutdown sequence proved;
- API cost and timeout precautions;
- teaching limitations, especially the lack of plan execution gating, file locking, full permission bubbling, and the simplified shutdown response type;
- generated artifacts and exact cleanup results.

Append the same operational evidence and the recommendation to start `s17_autonomous_agents` to `D:\Claude_learn\AGENTS.md`.
