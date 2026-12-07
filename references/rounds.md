# Running rounds: briefs, verification, synthesis

## Rounds 1 to 3

Rounds 1 and 2 use the formats in AGENTS.md, so the prompt only has to point at it:

```sh
./agents.sh prompt claude "Round 1: read AGENTS.md and follow the Round 1 instructions. Write rounds/r1-independent/claude.md."
```

`agents.sh` sends the prompt through Rex or Herdr, whichever the workers were started in. Keep each prompt to one line. Send each agent its own file name. For Round 2: "Round 2: all three Round 1 reports are in rounds/r1-independent. Follow the Round 2 instructions in AGENTS.md. Write rounds/r2-critique/<file>.md."

## Later rounds: write a BRIEF.md

Every round after 3 gets `rounds/rN-<slug>/BRIEF.md`. It is how a new question gets three independent answers instead of one, and it keeps each round self-contained, so an agent with no memory of earlier rounds can still do it. Include these sections:

```markdown
# Round N brief: <the question in plain words>

Orchestrator brief, <date>.

**Read first:** AGENTS.md; facts/facts.md (name the sections); the earlier round files or
deliverable sections this round builds on.

**Output:** write `rounds/rN-<slug>/<you>.md` and end it with `END OF REPORT`. Work
independently: don't read the other agents' rN files.

## Why this round
What the user asked (quote them), what the current recommendation assumes, and which
number or claim has no evidence behind it yet. Known facts, as a list.

## The question for everyone
One question with a concrete output: a central estimate and a range, probabilities with
evidence, scenarios with signposts. Then: does the current recommendation hold, flip, or
become a closer call?

## <prefix>-agy (scout): the data
Numbered list of what to find, and say plainly where no data exists.

## <prefix>-codex (skeptic and numbers): the model
The model to build, with every assumption shown; sensitivity tables; the break-even
probability compared with what the evidence supports; a check of the current numbers.

## <prefix>-claude (strategist): the judgment
Who decides, the scenarios that matter, what the user could observe to update, and a
plain-language answer or rule they can use.

## Rules
Facts only from facts/; URL, access date and [verified] or [unverified] for every claim; no personal details in
searches; no logins or contact; questions go to the orchestrator, in your report; style rules;
"analysis, not <regulated> advice".
```

Then prompt each agent:

```sh
for a in claude codex agy; do ./agents.sh prompt $a "New round: read rounds/rN-<slug>/BRIEF.md and follow it. Write your report to rounds/rN-<slug>/$a.md and end it with END OF REPORT. Work independently: don't read the other agents' rN files."; done
rounds/wait-for-reports.sh rounds/rN-<slug> 90    # as a background task if you can
```

Check `./agents.sh list` shortly after prompting. All three should show `working`. If one shows `blocked`, or reports no status, read its screen with `./agents.sh read <agent>`. If Codex is stuck on a hook review dialog, press Escape (`./agents.sh key codex escape`); don't approve hooks you didn't write.

## Verifying reports (orchestrator)

The agents are good researchers and confident writers, and the confidence is the risk. Before anything reaches the user:

1. **Facts about the user:** compare every claim about the user with `facts/facts.md`. Anything not there is either labeled `(inference)` or removed. This is the most damaging error type.
2. **Spot-check sources:** open the 3 to 6 sources that carry the decision (the numbers the recommendation rests on) and confirm the quoted text exists. Use your web fetch tool. If it can't parse a PDF, download it to a temporary folder and run `pdftotext`. Record each as confirmed, partly or not supported.
3. **Check the scout's report (agy) line by line.** It carries the most concrete names and figures, so it is where a number is most likely to be misapplied, for example a figure for one category cited for another, or stated as fact without being verified.
4. **Note what wasn't checked,** and say whether any of it carries the decision.

Write `rounds/rN-<slug>/orchestrator-review.md`:
- **Consensus:** the agents' figures side by side, and the range across them.
- **New rules worth adopting:** any decision rule an agent proposed that the others support.
- **Corrections adopted:** each error, its source, and the fix.
- **Spot-checks:** the quoted text, the source, and the verdict.
- **Not independently checked:** and whether any of it is load-bearing.
- **Decision for the deliverable:** what changes, and whether the headline changes.

## Synthesis and deliverables

- **Show the range across the three models,** not the average. A range such as "roughly X to Y", with the full tail, beats a false-precision point estimate. Disagreements that change the decision go to the user as "what would settle it".
- **Make a rule the user can use** ("choose A only if X happens before Y"), not just a number.
- **Version the deliverable** (Version N, date, what changed). Before rewriting it, keep a copy of the previous version, for example in `deliverables/previous/`.
- **Update everything derived from it** in the same pass: summary pages and versions for other audiences. If you leave one stale, say so when you report back.
- **Record new facts in `facts/facts.md`** with their sources, and close the open unknowns they answer.
- **Before publishing anything outside the machine** (artifacts, shared docs), check that the user approved sharing. Keep sensitive pages private by default.

## Questions from the agents

Workers send every question to you. They never ask the user, and they don't wait: each one states the assumption it worked from and carries on.

- **Collect them** from the "Questions for the orchestrator" section of each round file.
- **Answer from the facts first.** If `facts/` or a document in `facts/records/` already holds the answer, that is the answer. Don't bother the user with it.
- **Take the rest to the user, in chat.** Merge and de-duplicate first. Ask only the ones that change the decision, and say why each matters.
- **Pass the answers back.** Put them in the next prompt or brief, and say which assumptions turned out wrong. If a wrong assumption carries the recommendation, run another round on it.
- **A worker stuck on a question:** if `./agents.sh list` shows a worker `blocked`, read its pane with `./agents.sh read <agent>`. If it is waiting on a question, answer it with `./agents.sh prompt <agent> "<answer>"`, or tell it to state an assumption and go on.
- **Make questions easy to answer.** For numbers, offer ranges instead of asking for an exact figure. Always allow "not sure" or "prefer not to say".
- **Record every answer** in `facts/facts.md` with its source ("user, <date>"). The agents read the facts file.
- **Documents beat recall.** When an answer is in a document the user has (a contract, statements, an email), offer to read it with their permission rather than asking them to remember. Read it, cite the clause, and put the fact in `facts/` with the document as its source.
