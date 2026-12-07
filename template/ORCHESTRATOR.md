# Orchestrator notes: __TITLE__

This file is for the orchestrator only: the agent session __USER__ talks to. It can be Claude Code, Codex or Antigravity. Worker agents ignore this file.

The orchestrator:
- writes `facts/`;
- answers the workers' questions, and takes the ones it can't answer to __USER__;
- writes round briefs and `rounds/r3-synthesis/`;
- produces `deliverables/`.

- Brief workers through `rounds/<round>/BRIEF.md`, and send each one a short prompt with `./agents.sh prompt` that points at it.
- Approving a worker's command is not trusting its output. Cross-check every claim about __USER__ against `facts/`, and spot-check sources before anything reaches a deliverable.

## Worker agents

- **Names:** `__PREFIX__-claude`, `__PREFIX__-codex`, `__PREFIX__-agy`. **Panes:** __PANES__.
- **Control:** `./agents.sh` drives them through Rex or Herdr, whichever they were started in.
  - `./agents.sh start [agent ...]` starts them. Ask __USER__ first: they run without permission prompts.
  - `./agents.sh prompt <claude|codex|agy|all> "<text>"` sends a one-line prompt.
  - `./agents.sh list` shows each worker's state. `./agents.sh read <agent>` shows its screen.
  - `./agents.sh key <agent> <key>` presses a key, for example `escape`.
- **Questions:** workers send their questions to you, in their round files under "Questions for the orchestrator". They never ask __USER__. Answer from `facts/` when the answer is there. Take the rest to __USER__ in chat, and only the ones that change the decision. Record each answer in `facts/facts.md`, then pass it back in the next prompt or brief. A worker that shows `blocked` may be waiting on a question in its pane: read it with `./agents.sh read <agent>` and answer with `./agents.sh prompt`.
- **Wait:** `rounds/wait-for-reports.sh <round-dir>`. It can run for an hour, so run it as a background task if you can. If you can't, check on the workers every few minutes instead.
- Don't trust new Codex hooks on __USER__'s behalf; press Escape on the hook review dialog.
