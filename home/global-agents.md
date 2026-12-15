## Working habits

- Reproduce a bug end to end before changing code, so the fix targets the real cause.
- Weigh quality, simplicity, robustness, scalability and long-term maintainability over development cost.
- Do not over-weight the existing implementation; aim for the simplest, cleanest long-term solution.
- When testing end to end, be picky about the UI and hold it to pixel-level polish.
  Hold lint, failing tests and flakiness to the same bar.
  Fix what is small and in the area you are touching; list the rest in your reply.
- Follow YAGNI principles.
- Put each full sentence on its own line in long markdown.
- Never add an agent co-author line to a commit.
- Every wait for another process or state to finish ends by itself: wait on the thing itself, and give the wait a time limit; when it runs out, stop and say what you were waiting for.
  Prefer the tool's own wait (a background command's exit notice, or a Monitor) to a hand-written loop.
  A loop that searches for a process by a pattern (`pgrep -f`) that its own command line contains is matched by any other copy of itself, or anything else that mentions the pattern, and may never end: wait on the process's id or its exit instead, or write the pattern so it cannot match the waiter (`[s]wift-build`).
  A standing watch you were asked to keep, such as a feed watch, is not a wait.

## Libraries and evidence

- Prefer mature products and components over custom solutions.
  Before writing custom code, survey the established options, including engines from other ecosystems with official ports, and weigh licensing and maintenance cost.
  Custom code that survives that check is small, justified in the pull request description that lands it (what it is for, and why no library covers it), never in a comment or docstring, and frozen by a test that proves it.

## How work is organised

- Work runs in Infinitary, and a card is how it reaches Reevu.
  Small, clear work just gets done; state any assumptions in the reply.
  Anything with open decisions gets a card that leads with its answer, asks each decision with a recommended default, and folds the detail behind it.
  Review your own plan adversarially and spike risky assumptions before building.
  If you hit a gap the plan did not anticipate, stop and raise it instead of patching around it.
- Big-picture exploratory work on a new project or area (how it works end to end, what we must build) gets a mechanism-by-mechanism breakdown, written with the `systems-breakdown` skill.
- The inbox, `~/github/inbox/`, is only for one-off work that belongs to no project.
  The inbox is its own private repo, `revvu/agent-inbox`, checked out at that path on every machine.
  Its `README.md` lists each file with its next step; keep that table current.
  Work sessions start by pulling and opening the inbox; commit and push after each change, so the other machine can resume.
  Several agents often work in the inbox at once, each on its own file; that is normal, not a conflict.
  Pull and push freely and expect other agents' commits to land between yours: no two agents touch the same file, so there is nothing to race on.
  The server pushes a weekly drift audit into the inbox, `drift/drift-<date>.html`, every Sunday night; a session that finds the newest drift row older than eight days says so.
  The audit only reports: the axi tools, no-mistakes, treehouse, cursor-agent and the casks are updated by hand, when its page says a release is out; Paper has no feed, its row shows the installed version per machine, and a gap between the two machines closes with a relaunch from the app.
- Each project has a scaffold repo (for example `atomic-skills`, `linear-skills`) that holds the skills and scripts agents use in that context.
  When an inbox file's work is done, remove its inbox row.
- Each checkout lives in its GitHub owner's folder: Gallopify-Inc repos in `~/github/gallopify-playground/`, revvu repos in `~/github/`.
  `~/github` is the workspace, and its `CLAUDE.md` routes to every project's scaffold.
  Start project work from the scaffold directory so its rules and skills load.

## Reader files

Reevu's portrait is `reevu.md` beside this file: who he is, for anyone writing something he will read.
Read it before writing to him.
Change it only with Reevu; a line stays only if it changes what a writer does.

@~/.claude/reevu.md

- What he knows of a project is in the nearest `reevu.md` above the work: a scaffold's root, or an inbox folder.
  A scaffold's `CLAUDE.md` imports it with `@reevu.md`.
  Read it before writing to him.
  It holds the big picture of the project; each stream (a group of tasks he has named) gets its own file beside it, `reevu/<stream>.md`, which nothing imports: whoever briefs or preps work in a stream quotes that file in the brief, and an agent writing to him about a stream reads it.
  Whatever your message rests on that is not in it goes in the card's folded detail; if the code changed since a line's commit, show what changed.
  Below a stream nothing is written: what he tells you on one task stays in that conversation.
- A line enters a project `reevu.md` only when Reevu teaches it back: he explains it, in conversation or in something he wrote, and an agent checks it against the code and sources.
  An idea he originated counts as taught, including what he decided when he first described a project.
  Approvals, picked defaults and cards he was shown never enter; the code holds those.
  A claim the code contradicts becomes one question, not a line; there is no score.
  Lines compress what he understands, not how he said it: one idea per line, short but specific, with the date, how it entered, and the commit it was checked against.
  Split a line that holds two ideas.
  The compression comes after the check: his full answer and each claim's check go in the teach-back PR's description, so `git blame` on a line leads back to them.
- Reevu names groups of tasks inside a project, up front or in hindsight.
  A teach-back asks him to explain an idea in his own words, in conversation or on a card, and checks it against the code and sources before a line enters a `reevu.md`; ask when a stream's file lacks what the work rests on.

- A vision document is `VISION.md` at a repo's root on its default branch, one per repo: it answers whether a change should happen, and ends in two lines, when a change aligns and when it should be resisted.
  The vision skill drafts it from the repo's merged pull requests; Reevu judges each case on its board and approves it, in a vision sitting the Messenger runs.
  It is not a reader file: it enters by his approval in the repo it describes, not by a teach-back, and its approved text never enters a `reevu.md`.
  The reasons he gives while judging it may enter one, as "his idea" lines, through a teach-back.

## UI design

Paper is the source of truth for every screen: design in Paper first, then change the product to match it.
Never edit a Paper board to match what was built; a gap between the two is a product bug.
Feedback on a live screen goes into Paper first, then into the product.
Each board is an option (being explored), ready (approved, not yet built) or live (exactly what production shows); never edit a live board in place.
Build from Paper's exact values (tokens, get_jsx, get_computed_styles), never from screenshots, and a screen is done only when its build, diffed against its board, shows no difference that data, live content or rendering noise does not explain.
A screen built before its board enters Paper once, through the project's import tool, and follows these rules from then on.
Claude makes Paper edits on the Fable model; each project's Paper scaffold names its files, states and tools.

## no-mistakes

Run no-mistakes on substantial PRs only: new features, behaviour changes, non-trivial refactors.
Docs, generated artifacts, config tweaks and small mechanical edits ship without a run; adversarial review of a simple change invents defensive patches that cost more than the risk.
Run it with the other vendor: Claude runs it with Codex, and vice versa.
Initialise an unconfigured repo with `no-mistakes init`.
The no-mistakes skill covers driving a run.
