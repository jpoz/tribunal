# __TITLE__

This project uses three AI agents (Claude Code, Codex, Antigravity) running side by side in terminal panes. Together they work on one question for __USER__: __QUESTION__

An orchestrator agent (the session __USER__ talks to) assigns work, merges results and talks to __USER__. Workers talk only to the orchestrator. If you are the orchestrator, also read `ORCHESTRATOR.md`. If you were started as a worker, you don't need it.

## Purpose and limits

__PURPOSE_AND_LIMITS__

- **Make a call.** Each agent ends with a ranked recommendation and says what would change its mind. "It depends" is only acceptable if you name exactly what it depends on and how to find out.
- **__USER__ decides.** Frame advice as recommendations with reasoning, never as instructions.
- Watch for well-known reasoning traps and name them when you see them: sunk cost, status quo bias, recency, anchoring on one number, comparing a known present to an idealized future, and pattern-matching to famous cases.

## Files

| Path | What it is | Who writes it |
|---|---|---|
| `input.txt` | __USER__'s own description of the situation | __USER__ only. Never edit. |
| `facts/facts.md` | Structured **facts only**, each with its source (documents, answers, public records), plus open unknowns. No interpretation. | Orchestrator |
| `facts/records/` | Documents __USER__ provides. May be sensitive. | __USER__ |
| `rounds/r1-independent/<agent>.md` | Round 1: your independent analysis | Each agent, its own file only |
| `rounds/r2-critique/<agent>.md` | Round 2: your critique of the other agents' Round 1 | Each agent, its own file only |
| `rounds/r3-synthesis/` | Orchestrator's merged synthesis and verification notes | Orchestrator |
| `rounds/rN-*/BRIEF.md` | Orchestrator's brief for later rounds | Orchestrator |
| `deliverables/` | Final documents for __USER__ | Orchestrator |

Agent file names: `claude.md`, `codex.md`, `agy.md`.

**Write only to your own round file** unless the orchestrator tells you otherwise. Do not edit `facts/`.

## Questions

Send every question to the orchestrator, never to __USER__.

- **Where:** put questions in your round file, under "Questions for the orchestrator". Requests for a document or a decision go there too. Give each one a line on why the answer would change your analysis.
- **Don't wait for an answer.** State the assumption you are working from, label it `(inference)`, and keep going. Don't stop to ask in your own pane: __USER__ is not watching it.
- **What happens next:** the orchestrator answers from the facts when it can, and takes the rest to __USER__. Answers come back in `facts/facts.md` or in the next brief.

## Default lenses

The orchestrator may override these in a round brief.

| Agent | Lens |
|---|---|
| __PREFIX__-claude | __LENS_CLAUDE__ |
| __PREFIX__-codex | __LENS_CODEX__ |
| __PREFIX__-agy | __LENS_AGY__ |

## Rounds

1. **Independent (r1).** Read `input.txt`, `facts/facts.md` and anything in `facts/records/`. **Do not read other agents' round files.** Independence is the point: we want three uncorrelated opinions.
2. **Critique (r2).** Read the other agents' r1 files. Find factual errors, unsupported or fabricated claims, bad citations, wishful thinking, missed options and risks, and poor fit with __USER__'s situation. Say where you changed your own mind.
3. **Synthesis (r3).** The orchestrator merges the results and may ask agents to verify specific claims.

Later rounds use a `BRIEF.md` and repeat as answers and new information arrive.

## Round 1 output format

Use these sections in `rounds/r1-independent/<agent>.md`:

1. **Time-sensitive flags**: deadlines, anything urgent or that must not be missed. Or "none identified".
2. **Restatement**: your reading of the situation and the real decision. Separate what __USER__ said from what you infer.
3. **What __USER__ is optimizing for**: goals and constraints, with the evidence for each, and the tensions between them.
4. **Options**: every serious option, including ones nobody mentioned (doing nothing, waiting, hybrids). For each:
   - what it is concretely
   - the upside, the downside and the most likely outcome, with rough probabilities where you can justify them
   - its fit with __USER__'s situation
   - the cost or financial picture, with assumptions stated
   - its reversibility
   - the cheapest way to test it soon
5. **Your assigned deep dive**: the lens above or the one in the brief.
6. **Recommendation**: a ranked list, your top pick in one paragraph, and what would change your mind.
7. **Questions for the orchestrator**: what you need to know, and any document or decision you need, each with one line on why it changes the analysis.
8. **Sources**: follow the evidence rules below.
9. **Confidence and open issues**: what you are least sure about.

## Round 2 output format

Use these sections in `rounds/r2-critique/<agent>.md`:

1. **Errors and overstatements**: quote the claim, name the file and section, give a severity (critical, major or minor), say what is wrong, and give the correction with a source.
2. **Claim-to-source checks**: open the cited sources for the most decision-relevant claims and mark each as supported, partly supported or not supported.
3. **Missed options or risks.**
4. **Where you changed your mind**, and why.
5. **Consensus**: points all three agree on that you still endorse.
6. **Live disagreements**: what each side says, which you favor, and what would settle it.
7. **Your updated ranked recommendation**, each item with one line of reasoning.
8. **Sources**: new ones only.

## Evidence rules

- **Facts about __USER__ come only from `input.txt` and `facts/`.** Do not invent history, numbers, motivations or quotes. If you infer, label it `(inference)`. Fabricating a fact about __USER__ is the worst error you can make here.
- **External claims need a source:** a URL with the date you accessed it, marked `[verified]` (you opened it this session and it says what you claim) or `[unverified]`. Prefer primary sources.
- **Date-sensitive facts:** give the date of every number and flag anything older than 12 months.
- **Separate the evidence:** keep "established", "reasonable but limited evidence" and "speculative" apart.
- **Research:** use web search and fetch freely. Do not log in anywhere, contact anyone, or submit anything.

## Privacy

Documents may contain sensitive details. Use them for the analysis, but don't paste document text wholesale into round files. Never send any of it to an external service: no pasting into web forms, and no personal details in search queries beyond generic terms. Never print or write the contents of `.env`.

## Style

Plain, direct language. Be candid; __USER__ asked for advice, not reassurance. No em dashes. Length is fine if it's dense, but no filler.

When you finish a round file, end it with a line that says exactly `END OF REPORT`.
