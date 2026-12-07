---
name: tribunal
description: Run a "tribunal". Three AI agents (Claude Code, Codex, Antigravity) run side by side in Rex or Herdr panes and research one complicated, contentious or high-stakes question independently, critique each other, and get merged by you, the orchestrator, into a verified, sourced recommendation. Use it whenever the user says "tribunal", "council", "spin up the agents", "get three opinions", or "have the agents research X". Also use it when they want deep, multi-angle, evidence-checked research on a hard question (a choice between options with real tradeoffs, a claim that credible sources dispute, a technical architecture, a forecast), even if they don't name the method. It covers starting a new tribunal project from scratch, and running a new round (a BRIEF.md) on an existing one. A full run takes an hour or more, so confirm with the user before starting one they did not ask for by name.
---

# Tribunal

**What it is:** three different AI agents work on the same question in parallel, without seeing each other's work. They then critique each other's reports, and you merge the results. You are the orchestrator: the agent session the user talks to. You can be Claude Code, Codex or Antigravity. The three workers are always one of each, so one of them is the same program as you, running as a separate session. The workers are separate agents in panes of a terminal multiplexer: Rex or Herdr, whichever the user has. Every project has an `agents.sh` script that starts, prompts and checks the workers through either one, so the steps below are the same for both.

**Why it works:** three different models with different lenses produce uncorrelated errors. Critique catches fabrications and bad citations. Your own verification catches what all three missed. The output is a recommendation the user can act on, with the evidence and the uncertainty visible.

**The flow:**
1. Set up the project.
2. Gather facts from the user.
3. Round 1 (independent), Round 2 (critique), Round 3 (your synthesis).
4. Write the deliverable.
5. Run later rounds as new questions and facts arrive.

## Is a project already running?

Look for `AGENTS.md` plus a `rounds/` folder in the working directory. Then run `./agents.sh list` to see the project's workers, which share a prefix (for example `cc-claude`, `cc-codex`, `cc-agy`).
- **If yes,** skip to "Later rounds". Read the project's AGENTS.md, ORCHESTRATOR.md, the facts file and the latest synthesis first. If a worker shows `not started` or `exited`, start it again with `./agents.sh start <agent>`, after asking the user.
- **If the user has several tribunal projects,** make sure you prompt the right set. Each project's `agents.sh` only reaches its own workers, so run it from the project the question belongs to. Don't prompt another project's agents without the user's say. If "the tribunal" is ambiguous, use the agents of the project you're in and tell the user which ones you used.
- **Older projects** have `start-agents.sh` and no `agents.sh`. They are Herdr only: use `herdr agent list` and `herdr agent prompt <prefix>-<agent> "<text>"` as their CLAUDE.md says. Their orchestrator notes are in CLAUDE.md, not ORCHESTRATOR.md. Some also have an `interview/` folder, a phone question page this skill no longer includes: leave it alone unless the user asks about it.

## 1. Set up a new tribunal

`<skill>` below is the folder this SKILL.md is in.

1. **Warn the user that this takes a long time, and get a yes.** Before anything else, tell them plainly:
   - **Time:** a full tribunal usually takes an hour or two. Round 1 alone is 30 to 60 minutes, and Round 2 and your synthesis come after it.
   - **Cost:** three agents run at high reasoning effort the whole time, so it uses a lot of tokens on all three accounts.
   - **What they'll be asked:** to describe the question, and to approve starting the agents.

   Go on only when they say yes. If they did not ask for a tribunal by name, offer it in one line with the time and cost, and wait for their answer. For a quick question, say that a tribunal is the wrong tool and just answer it.
2. **Check the tools.** Run `<skill>/template/agents.sh check`. A tribunal needs Rex or Herdr, plus the `claude`, `codex` and `agy` commands. If the check reports an error or anything missing, stop and tell the user exactly what it said and what to install. Don't go on to gathering the question, and don't try to run the workers some other way.
3. **Get the question.** Have the user describe the situation in their own words, then save it verbatim to `input.txt`. Only the user ever edits that file. Ask for the decision, the deadline, and what a good outcome looks like.
4. **Scaffold the folder:**
   ```sh
   <skill>/scripts/new-tribunal.sh ~/Developer/<topic> <prefix> "<Title>" "<User's first name>"
   ```
   Pick a short prefix that doesn't clash with another tribunal's workers (on Herdr, check `herdr agent list`).
   The script copies `template/`: `AGENTS.md`, `ORCHESTRATOR.md`, `CLAUDE.md`, `agents.sh`, `rounds/wait-for-reports.sh`, `facts/`. It also lists the placeholders left to fill. It refuses to scaffold if neither Rex nor Herdr is installed.
5. **Fill in AGENTS.md:**
   - `__QUESTION__`;
   - `__PURPOSE_AND_LIMITS__`;
   - the three `__LENS_*__`.

   Read `references/lenses.md` for how to write lenses and limits, with starting points for the common kinds of question: a choice between options, a contested question, a technical decision, a forecast. The limits matter most where the question touches a regulated subject (medicine, law, tax, investment). Write them before Round 1 so every agent inherits them.

   Also add any project-specific rules the user gives you, such as names never to search for, people to refer to only by role, or pronouns.
6. **Write facts:** put what you already know into `facts/facts.md`, as facts only, each with a source. Ask for any documents that bear on the question (contracts, reports, data) and put them in `facts/records/`.
7. **Start the workers.** Ask the user first: the flags let the agents run commands without approval, so confirm they're fine with that for this folder.
   - **On Rex:** run `./agents.sh start` from the project folder. It opens the three workers side by side in a new tab named `<prefix> tribunal`.
   - **On Herdr:** create three panes in the user's workspace, each at a shell prompt in the project folder. Then run `CLAUDE_PANE=.. CODEX_PANE=.. AGY_PANE=.. ./agents.sh start`.
   - **Check they are ready:** run `./agents.sh list`, then `./agents.sh read <agent>` for each one. A new folder usually brings up first-run dialogs: "do you trust this folder?" in Claude Code and Antigravity, and "update available" in Codex. A worker showing `blocked` is waiting on one. Tell the user what each dialog asks, and with their say answer it with `./agents.sh key <agent> <key>` (for example `enter`, `down`, `escape`). Skip updates. Go on only when all three sit at an empty input box.
   - Fill `__PANES__` in ORCHESTRATOR.md with where the workers run (the Rex tab name, or the Herdr pane ids).
8. **Gather more facts.** Ask the user, in chat, only the questions that change the analysis. Record every answer in `facts/facts.md` with its source.

## 2. Rounds 1 to 3

See `references/rounds.md` for exact prompts and the verification checklist.
- **Round 1 (independent):**
  - Prompt each agent with `./agents.sh prompt <agent> "<text>"` to follow the Round 1 instructions in AGENTS.md.
  - Wait with `rounds/wait-for-reports.sh rounds/r1-independent 90`. Run it as a background task if you can, so you can keep talking to the user. If you can't, check `./agents.sh list` and the round folder every few minutes instead of blocking on it.
  - While you wait, tell the user what each agent is doing and how long it usually takes (30 to 60 minutes).
- **Round 2 (critique):** each agent reads the others' reports and attacks them.
- **Round 3 (synthesis):** this is yours.
  - Verify the reports: facts about the user against `facts/`, spot-checks of the sources the decision rests on, and agy line by line.
  - Deal with the agents' questions. They are addressed to you: answer from the facts where you can, and take only the rest to the user.
  - Write `rounds/r3-synthesis/synthesis.md`.

## 3. The deliverable

Write `deliverables/report.html`, or whatever form the user wants.
- **Headline:** one sentence giving the recommendation and its condition.
- **Structure:** where things landed; the key numbers with ranges across the three models; the rules the user can apply; what would change the call; still-open items with owners; and "check with a professional" flags.
- **Labels:** version and date every deliverable, and keep the previous version before rewriting.
- **Derived pieces:** when the user wants a summary page or a version for another audience, derive it from the deliverable, and update all of them together on later rounds.
- **Publishing:** keep sensitive pages private, and confirm with the user before publishing anywhere external.

## 4. Later rounds

When a new question comes up ("what if X changes?", "is the estimate for Y realistic?"), or a number in the deliverable has no evidence behind it:
1. Tell the user that a new round takes about as long as Round 1 did, usually 30 to 60 minutes, and that they can keep working while it runs.
2. Write `rounds/rN-<slug>/BRIEF.md`, using the template in `references/rounds.md`. Quote the user's question, say what the current plan assumes, and give each agent its own part.
3. Prompt all three and wait, in the background if you can. Check `./agents.sh list` to confirm all three show `working`. If one shows `blocked`, or no status at all, look at its screen with `./agents.sh read <agent>`.
4. Verify and write `orchestrator-review.md`. Then update the deliverable, every derived piece and `facts/facts.md` in one pass. When you report back, list exactly what changed and where.

If the answer to a question is sitting in a document the user has, offer to read it instead of running a round. Ask permission to open their email or files first. Then cite the clause, and record the fact with its source.

## Rules that keep it trustworthy

- **Facts about the user come only from the user and their documents.** Invented history, numbers or motives are the worst failure. Require `(inference)` labels.
- **Approving a worker's command is not trusting its output.** You verify before anything reaches the user.
- **Workers' questions come to you, not the user.** Workers write their questions in their round files and carry on with a stated assumption. Answer from `facts/` when you can. Take only the ones that change the decision to the user, in chat. Record the answers in `facts/facts.md` and pass them back in the next prompt or brief. See `references/rounds.md`.
- **Privacy:**
  - Workers never put the user's name, employer, numbers or other personal details into searches or external services.
  - Never print `.env`.
  - Don't open files outside the project unless the user says so.
- **Limits for workers:** no logins, no contacting anyone, no submitting forms.
- **If your own sandbox blocks a command** (`rex` or `herdr`), tell the user and ask them to allow it. Don't switch your own session to a no-approval mode to get around it.
- **Codex hooks:** press Escape on the "review hooks" dialog (`./agents.sh key codex escape`). Never approve hooks you didn't write.
- **Make a call.** Agents and the deliverable give probabilities and a ranked recommendation, plus what would change it. Flattery and hedging are both failures.
- **Watch file names on macOS:** the filesystem is case-insensitive, so an agent's `claude.md` shows up as `CLAUDE.md`. Read it either way.
