# Tribunal

An agent skill that convenes a tribunal of three different AI agents to answer one complicated or contentious question. It installs into [Claude Code](https://claude.com/claude-code), Codex and Antigravity, and you can start a tribunal from any of them.

Claude Code, Codex and Antigravity each research the question independently, without seeing each other's work. They then critique each other's reports. The session you talk to (the orchestrator) checks the claims against your facts and the cited sources, and merges everything into one sourced recommendation.

It is built for questions where a single confident answer is not good enough: a choice between options with real tradeoffs, a claim that credible sources dispute, a technical architecture, a forecast.

> **A tribunal is slow.** Plan on an hour or two from question to recommendation, with three agents running at high reasoning effort the whole time. It is for questions that are worth that. The skill tells you this and asks before it starts.

## Why three agents

- **Uncorrelated errors.** Three different models with three different lenses make different mistakes, so the mistakes are easier to see.
- **Critique catches fabrication.** Each agent opens the others' sources and marks claims as supported, partly supported or not supported.
- **A final check.** The orchestrator verifies facts about you against what you actually said, and spot-checks the sources the recommendation rests on.

The output shows the range across the three models and what would change the call, not a single false-precision answer.

## How a tribunal runs

1. **Setup.** You describe the situation in your own words. The orchestrator scaffolds a project folder and gives each agent a lens (strategist, skeptic and numbers, scout).
2. **Facts.** Your description, your documents and your answers go into a facts file. Agents may use only those facts about you.
3. **Round 1, independent.** Each agent writes its own analysis. Expect 30 to 60 minutes.
4. **Round 2, critique.** Each agent reads the other two reports and attacks them.
5. **Round 3, synthesis.** The orchestrator verifies, merges and writes the deliverable.
6. **Later rounds.** New questions get a short brief and another three independent answers.

The workers never ask you anything directly. Their questions go to the orchestrator, which answers from your facts where it can and brings you only the ones that change the decision.

## Requirements

- [Rex](https://www.superlogical.com/rex) or [Herdr](https://herdr.dev), which runs the agents in panes and lets the orchestrator prompt them. The skill uses whichever one your terminal is running in, and stops with an error if neither is installed.
- All three agent programs, because each one is a worker. Whichever one you start the tribunal from is also the orchestrator.
  - [Claude Code](https://claude.com/claude-code) (`claude`)
  - The Codex CLI (`codex`)
  - The Antigravity CLI (`agy`)
- `bash`, `perl` and `python3`

Developed and used on macOS. Linux should work but is untested.

Three agents running at high reasoning effort for an hour use a lot of tokens. Check your plan limits before you start a round.

## Install

```sh
git clone https://github.com/jpoz/tribunal ~/tribunal
~/tribunal/install.sh
```

The installer links the folder into the skills folder of each agent it finds: `~/.claude/skills/`, `~/.codex/skills/` and `~/.gemini/config/skills/`. Keep the cloned folder where it is, since the agents use it through those links. `git pull` there updates all three.

- To install for only some of them, name them: `~/tribunal/install.sh codex agy`.
- To uninstall: `~/tribunal/install.sh --remove`.
- If you only use Claude Code, cloning straight into `~/.claude/skills/tribunal` also works.

Start a new session afterwards so the skill is picked up.

**Status:** the skill was built and used with Claude Code as the orchestrator. Codex and Antigravity load it, but a full run started from either one has not been tested yet.

## Use

In Claude Code, Codex or Antigravity, in a Rex or Herdr terminal, say something like:

> Run a tribunal on whether we should rewrite the billing service or keep patching it.

The skill takes it from there. It asks for the decision, the deadline and what a good outcome looks like, then walks through the steps above. It asks before it starts the worker agents.

To run another round on an existing tribunal, open your agent in that project folder and ask your new question.

## What's in the repo

| Path | What it is |
|---|---|
| `SKILL.md` | The skill itself: the orchestrator's instructions |
| `references/lenses.md` | How to give each agent a lens, with starting points by kind of question |
| `references/rounds.md` | Prompts, the brief template and the verification checklist |
| `install.sh` | Links the skill into each agent's skills folder |
| `scripts/new-tribunal.sh` | Scaffolds a project folder from `template/` |
| `template/` | The project folder: agent instructions, `agents.sh` (starts and prompts the workers through Rex or Herdr), the round scripts |

## Safety

Read this before you run it.

- **The workers run without permission prompts.** `agents.sh start` starts Claude Code and Antigravity with `--dangerously-skip-permissions`, and Codex with `--dangerously-bypass-approvals-and-sandbox`. They can run any command on your machine without asking. The skill asks you before starting them. If you are not comfortable with that, edit the flags in `template/agents.sh`.
- **Project folders hold personal information.** Your description, documents and answers live there in plain text. Keep those folders out of public repositories and shared drives.
- **This is analysis, not professional advice.** The agents are told to flag anything medical, legal, tax or investment-related as something to check with a professional. Do that.

## License

[MIT](LICENSE)
