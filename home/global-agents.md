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

- Work is planned on Lavish pages, with depth matched to the task.
  Small, clear work just gets done; state any assumptions in the reply.
  Anything with open decisions gets a page that states the problem, each decision with a recommended default, and the plan.
  Review your own plan adversarially and spike risky assumptions before building.
  If you hit a gap the plan did not anticipate, stop and raise it instead of patching around it.
- Every Lavish page layers conceptually: the problem and who it is for, the core idea and its words, the core mechanisms, the general architecture and stack, each part in depth, risks and alternatives, decisions, the plan, the log.
  Each section uses only concepts introduced before it; push detail down to its layer and leave a short summary above.
  `~/github/inbox/treadmill/treadmill.html` is the model.
- Big-picture exploratory work on a new project or area (how it works end to end, what we must build) gets a mechanism-by-mechanism breakdown, written with the `systems-breakdown` skill.
- Project work, and the Lavish pages that plan or explain it, live in Treadmill, not in the inbox or inside a project repo.
  A page that drives work is a task, written with the `treadmill-prep` skill; a page that drives no task (a plan, a glossary, a finding) is a note beside the project's tasks, added with `treadmill note <project> <file>`.
- The inbox, `~/github/inbox/`, is only for one-off work that belongs to no Treadmill project.
  The inbox is its own private repo, `revvu/agent-inbox`, checked out at that path on every machine.
  Its `README.md` lists each page with its next step; keep that table current.
  Work sessions start by pulling and opening the inbox; commit and push after each page change, so the other machine can resume.
  Several agents often work in the inbox at once, each on its own page; that is normal, not a conflict.
  Pull and push freely and expect other agents' commits to land between yours: no two agents touch the same file, so there is nothing to race on.
  The server pushes a weekly drift audit into the inbox, `drift/drift-<date>.html`, every Sunday night; a session that finds the newest drift row older than eight days says so.
  The audit only reports: the axi tools, no-mistakes, treehouse, cursor-agent and the casks are updated by hand, when its page says a release is out; Paper has no feed, its row shows the installed version per machine, and a gap between the two machines closes with a relaunch from the app.
- Each project has a scaffold repo (for example `atomic-skills`, `linear-skills`) that holds the skills and scripts agents use in that context.
  When an inbox page's work is done, remove its inbox row.
- Each checkout lives in its GitHub owner's folder: Gallopify-Inc repos in `~/github/gallopify-playground/`, revvu repos in `~/github/`.
  `~/github` is the workspace, and its `CLAUDE.md` routes to every project's scaffold.
  Start project work from the scaffold directory so its rules and skills load.

## Reader files

Reevu's portrait is `reevu.md` beside this file: who he is, for anyone writing something he will read.
Read it before writing to him.
Change it only with Reevu; a line stays only if it changes what a writer does.

@~/.claude/reevu.md

- What he knows of a project is in the nearest `reevu.md` above the work: a scaffold's root, or an inbox page's folder.
  A scaffold's `CLAUDE.md` imports it with `@reevu.md`.
  Read it before writing to him.
  It holds the big picture of the project; each stream (a group of tasks he has named) gets its own file beside it, `reevu/<stream>.md`, which nothing imports: whoever briefs or preps work in a stream quotes that file in the brief, and an agent writing to him about a stream reads it.
  Whatever your message rests on that is not in it goes in the working; if the code changed since a line's commit, show what changed.
  Below a stream nothing is written: what he tells you on one task stays in that conversation.
- A line enters a project `reevu.md` only when Reevu teaches it back: he explains it, in conversation or in something he wrote, and an agent checks it against the code and sources.
  An idea he originated counts as taught, including what he decided when he first described a project.
  Approvals, picked defaults and pages he was shown never enter; the code holds those.
  A claim the code contradicts becomes one question, not a line; there is no score.
  Lines compress what he understands, not how he said it: one idea per line, short but specific, with the date, how it entered, and the commit it was checked against.
  Split a line that holds two ideas.
  The compression comes after the check: his full answer and each claim's check go in the teach-back PR's description, so `git blame` on a line leads back to them.
- Reevu names groups of tasks inside a project, up front or in hindsight.
  Teach-backs, in any project, follow Treadmill's teach-back skill, `~/github/treadmill/skills/teach-back/SKILL.md` in the workspace: read it for when to ask and how to run one.
- A vision document is `VISION.md` at a repo's root on its default branch, one per repo: it answers whether a change should happen, and ends in two lines, when a change aligns and when it should be resisted.
  The vision skill drafts it from the repo's merged pull requests; Reevu judges each case on its board and approves it, in a vision sitting the Messenger runs.
  It is not a reader file: it enters by his approval in the repo it describes, not by a teach-back, and its approved text never enters a `reevu.md`.
  The reasons he gives while judging it may enter one, as "his idea" lines, through a teach-back.

## Lavish skins

A Lavish skin is a DaisyUI 5 theme on the Tailwind v4 browser + DaisyUI CDN runtime, in a `.lavish-shared/lavish-skin.css` file; inline it into the page.
A page wears its project owner's skin: a Gallopify-Inc project's page the Gallopify skin, `~/github/gallopify-playground/.lavish-shared/lavish-skin.css`; a revvu project's page the plain skin, `~/github/.lavish-shared/lavish-skin.css`, which home-manager links from this repo's `home/lavish/plain-skin.css`.
This holds wherever the page sits, Treadmill's tasks and notes included, since one tasks repo holds both owners' projects.
A page outside any project wears the nearest `.lavish-shared/lavish-skin.css` above its directory; offer to create one where none fits.

## Lavish page standard

A reader who sees only the top of a page knows what is being solved and what it needs, without opening anything else.
- A page can carry one form line, a lavish-form meta tag in its head holding the form Reevu asked for, in his words.
  It overrides this standard's defaults for that page (picture first, a visual per section, agent folds); every brief that touches the page quotes it verbatim, and the reader review checks the page against it.
- Bottom line first: the first screen names the thing and says where it stands and what it needs from whom, beside a picture of the whole (a diagram, map, wireframe or animated flow).
  A page that proposes work says it in one plain paragraph that starts with "Problem:", at most three sentences: what we are solving, what done looks like, and what it needs (people, access, decisions). No label-and-value table.
  A page that reports on work leads with the verdict and the asks, grouped by who holds them.
- Overview first, detail on demand, with the fold dividing two readers: the default view is for Reevu, blackboxes at the level of the decisions he holds and everything he needs to act; behind a closed fold, under a label that names the concept, is complete context for an agent carrying the work, written for an agent to take in (ids, files, sources, done-checks), not polished prose.
  What neither reader needs is deleted, and nothing is more than two opens deep.
  No word limit: the test is whether a reader who stops at the first screen can act.
- Labels speak the reader's language; a fact has one home and is linked from everywhere else; items of the same kind share one shape; every section opens with a visual that the text only labels.
- Choose the body visuals by page type: a step track for builds and trackers, a diagram or clickable map for systems and bugs, decision cards with a recommended default for anything waiting on the user.
- History, logs and evidence go in collapsed sections at the end or on a linked page.
- Use motion freely wherever it explains something (work flowing, state changing, progress filling), and always honour reduced motion.
- The reference examples are `~/github/inbox/lavish/page-styles.html` (the options tried), `~/github/inbox/firstmate/firstmate-resync.html` (the standard applied) and the Schwab Atlas, Treadmill note `schwab-map-atlas` in project `schwab` (overview first, detail on demand).
- End every Lavish page with the `lavish-page` skill's review: a fresh agent playing Reevu lists what stops him acting, a fact judge checks the claims the page rests on, an agent reader checks that the folds carry enough to take the work forward, and the writer answers each item from evidence or marks it unknown.
  This covers every Lavish file, prepped tasks included.
  The review's log stays off the page: the page carries a one-line review mark, and the log lands in the commit or PR that lands the page.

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
