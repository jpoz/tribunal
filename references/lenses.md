# Lenses and limits

Each agent gets a lens so the three reports cover different ground instead of converging on the obvious answer. The three seats:

- **Claude: the strategist.** Judgment: what is really being asked, what matters most, and the long view.
- **Codex: the skeptic and numbers person.** Explicit models, stated assumptions, and holes poked in every answer, including the favorite.
- **Antigravity (agy): the scout.** The concrete landscape: real names, real data, prior cases, and cheap ways to test.

Fill `__LENS_*__` and `__PURPOSE_AND_LIMITS__` in AGENTS.md before Round 1.

## Writing a lens

- **One or two sentences each.** Say what the agent owns and what it must produce.
- **No overlap.** Each lens owns a different kind of evidence: judgment, calculation, or what exists in the world. If two lenses would lead to the same searches, redraw them.
- **End in something concrete.** A model with its assumptions, a ranked list, a table of sources. "Think about X" is not a lens.
- **Aim one lens at the favorite.** If the user already leans one way, tell the skeptic to attack that answer hardest.
- **Use the user's words.** Take the terms and the options from `input.txt`, so the reports answer the question that was asked.

## Starting points by kind of question

These are starting points. Edit them for the specific case.

### A choice between options

- **Claude (fit and tradeoffs):** what the choice is really for, the criteria and how much each one weighs, the options nobody listed (do nothing, wait, a hybrid), and how reversible each option is.
- **Codex (numbers and failure cases):** a cost and outcome model with every assumption shown, sensitivity tables, break-even points, and the downside case for each option.
- **Agy (landscape):** what others in the same position chose and how it turned out, comparable cases, current data, and the cheapest way to test each option before committing.

### A contested question

Use this when informed people or credible sources disagree.

- **Claude (the argument):** the strongest version of each position, and where they really differ: on facts, on values, or on definitions. What evidence would settle it.
- **Codex (the evidence):** how strong the evidence behind each claim is, which results have been repeated, where the numbers don't hold up, and what each side leaves out.
- **Agy (the sources):** who holds which position and on what basis, the primary sources, the most recent data, and any interest a source has in the answer.

### A technical or architecture decision

- **Claude (architecture):** the requirements, the long-term maintenance cost, the fit with the team, and reversibility.
- **Codex (skeptic):** failure modes, load and cost math, migration risk, and benchmarks it actually runs.
- **Agy (ecosystem):** real-world adopters, maturity, community health, licensing, and prior art.

### A forecast

- **Claude (scenarios):** the plausible scenarios, what drives each one, and the early signs that would show which is unfolding.
- **Codex (base rates):** how often this kind of thing has happened before, the reference classes that apply, and explicit probabilities with their reasoning.
- **Agy (current signals):** the latest data, announcements and leading indicators, each with a date.

### Anything else

Keep the three roles: judgment, numbers and skepticism, and the concrete landscape. Split the question so that each agent could be right or wrong independently of the other two.

## Limits

Write the limits into Purpose and limits before Round 1, so that every agent inherits them.

- **Regulated subjects.** Where the question touches medicine, law, tax or investment, the reports are analysis, not professional advice. Name the kind of professional to check with, and say why it matters to the answer. Frame anything irreversible as something to discuss with that professional, never as something to just do. Put any urgent safety warning at the top of every report.
- **Tested or read.** Have agents say plainly whether a claim comes from documentation, from a cited source, or from something they ran themselves.
- **The user's own rules.** Add anything the user asks for, such as names never to search for, or people to refer to only by role.
