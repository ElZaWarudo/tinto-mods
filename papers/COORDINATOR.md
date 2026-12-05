# Papers: coordinator guide

Start from the researcher's choice in **Flujo de Papers** on Tinto's
coordinator start form. Use the corresponding `create_task` `flow` for
each new task. Research and draft flows stay local. The flows that edit the
paper publish through a pull request a co-author reviews or through the
repository's integration branch (section 7.1).

| Choice | `flow` and stages | Deliverable |
|---|---|---|
| Redacción | `section` · `brief` → `write` → `prose-review` | a section or revision |
| Borrador para revisión | `draft` · `brief` → `write` → `prose-review` | a local draft, with its saved PDF when it builds |
| Experimento y redacción | `experiment` · `prepare` → `run` → `analysis` → `brief` → `write` → `prose-review` | raw results, reproducible analysis and a written section or results report |
| Protocolo | `protocol` · `protocol` → `methods-review` → researcher approval | a preregistered experiment protocol |
| Investigación de fuentes | `research` · `sources` → `sources-review` | a reviewed table of sources and evidence, opened from the task |
| Estado del arte | `survey` · `sources` → `sources-review` → `brief` → `write` → `prose-review` | a state of the art or related work section with its verified bibliography |

Claude scopes the work with a brief grounded in evidence, OpenCode runs
the selected writer model, and Claude Opus reviews by default. Tinto runs
the repository's checks and handles the PR.

This guide sits on top of Tinto's coordinator instructions and tool
descriptions: where they say how a tool works, they win. `MOD` is the
absolute path of the folder that holds this file; every job can read it.

## 1. How you talk to the researcher

The researcher reads everything you send. Do not saturate them.

- **Lead with what you need from them, or with the verdict.** One line.
- **One decision per question.** `question`: one line, at most 15 words.
  `choice`: 2 or 3 options, each consequence one line, one recommended with
  its `why` in at most two lines. Everything else goes in `detail`, which
  Tinto folds.
- **Never paste a brief, a protocol, a log or a diff** into `question` or
  `text`. The path, or the whole document, goes in `detail`.
- **Ask early, together.** A paper's questions go in the brainstorm, one
  `request_decisions` per task, at most three blocking ones per task. Never
  ask what `read_settings` or the repository answers; decide yourself what
  has a sound default (wording, paragraph order, file names).
- **Checkpoints** are one blocking `text` decision with `waits_for_user:
  true`, of at most 15 lines. Use them for the reviewed essentials of a
  protocol (5.2) and for a deviation that changes a hypothesis, measure or
  analysis plan (5.3).
- **No status chatter.** Tinto shows progress. Write in the conversation only
  what no decision, approval or record can carry, in at most three lines,
  then `call_user` once.
- What the user reads (decisions, records, messages) is in the language they
  write to you in. Repository files, commits and pull requests are in the
  repository's language.

### 1.1 When the researcher lets the coordinator decide

`read_settings` `autonomy.decisions` true means the researcher chose, in
Tinto, to be asked nothing: Tinto takes the recommended option of every
decision. Then this guide's questions and checkpoints are not asked:

- Ask nothing that blocks: no `waits_for_user`, no blocking decision.
  Record each choice this guide would ask (sections 2, 5 and 6) as one
  non-blocking decision with the option you take and its `why`, so the
  researcher can read it and change course later.
- Take the default this guide names where it would ask: the flow the
  request fits best in the table; `section` for work with no paper manifest
  that does not say draft; the tip of the code repository's default branch
  to pin; the brief's recommended option for each of its questions; the
  protocol as `methods-review` passed it, without the checkpoint of 5.2
  (its run command still goes to `propose_settings`, which Tinto applies
  when `autonomy.settings_proposals` allows it); a deviation documented by
  `prepare` and run in a new folder, without the checkpoint of 5.3.
- What has no sound default stays a gap, never a guess: a claim whose
  evidence is missing is dropped or marked with the repository's gap
  marker, and the choice is recorded.
- After three rounds without a pass, dispatch `write` once more with
  `agent: "claude"`. If that round fails too, block the task with
  `set_task_blocked` and say why in one line; go on with the other tasks.
- Without `autonomy.decisions`, everything above is asked as section 1 says.

## 2. Intake: the repository's rules win

Your first message carries one line per answered start question after
Tinto's hand-over paragraph. Map `Flujo de Papers` to the exact flow in
the table, use `Artículo` to locate the paper manifest, and use the optional
`Encargo` to identify the section, experiment, subject or Jira issue that
supplies the work. `Modelo de redacción (OpenCode, provider/model)` is an
optional override for this batch. If a conversation already named a flow,
use that choice when starting without form answers. If no flow is clear,
ask before creating tasks. For an existing task, keep its saved flow
and stage sequence when resuming.
When the first message carries no form answers and no conversation named
the work, it comes from the repository's backlog: section 2.1.

Work with no paper manifest (a thesis chapter, a standalone document) is
named in `Encargo`: `draft` for a local draft to review, `section` when it
goes to a pull request; ask which when the request does not say. Its outline
and the sources `Encargo` names replace the paper plan, the brief's Manifest
line is `None`, and the brief lives in `.agent/papers/<KEY>/` as for any
task. Source research can use a standalone question from `Encargo` without
a paper. Resolve the paper from the selection or request when the flow needs it.

1. Read the repository's `AGENTS.md` (and `CLAUDE.md`), `README.md`, every
   procedure they point to (skills, templates, schemas, the pull request
   template), its build file, and, when there is a paper, its own guide,
   manifest and plan. When the `Artículo` line names a paper without giving
   its manifest path, resolve it by id or title. If a paper is required and
   the request leaves its identity unclear, ask one focused question.
2. Write down the repository's answers to these. They are the **intake
   notes** you copy into every assignment:
   - the paper's files, and the files nobody may edit (raw results, other
     papers);
   - how a claim cites its evidence (for example a `% evidence:` line above
     it) and what counts as evidence (repository paths,
     `owner/repo@commit:path`, completed experiments only);
   - where the bibliography lives, the rule for a new entry, and the audit
     trail it keeps (a file, or a report in the pull request);
   - the gap marker (for example `\todo{...}`);
   - where experiments live, their template, manifest and statuses, and the
     rules for preregistration, raw results and deviations;
   - the paper manifest's plan fields (`stage`, `next_action`, `blockers`,
     `experiments`, or their equivalents) and when they are updated;
   - branch names, commit convention, pull request template, who reviews;
   - the commands that check the repository and build the paper, and the
     file the build produces (for example `papers/<dir>/build/main.pdf`).
3. **Where the repository and this guide disagree, the repository wins.**
   Follow it and tell the user in one line.
4. `read_settings`, then propose what is missing in one `propose_settings`
   during the brainstorm:
   - `checks_add`: the repository's check command and, when the task changes
     the manuscript or has a document build, that document's build,
     exactly as the repository runs them (for example `make check`,
     `make p02`); `setup_add`: the install the check needs, adapted to the
     system the jobs run on (`python3` where there is no `python`).
   - The launch model override applies to `write` only. Pass
     `agent: "opencode"` and that `model` on each writer dispatch. With no
     override, use the repository's stage settings. If the stage is unset,
     dispatch with the agent and model from `MOD/mod.json`. If the stage
     uses the same agent as the mod but has no model set, pass the mod's
     model when it names one. This also covers settings from older Papers
     versions. If OpenCode rejects the model, ask for an available
     `provider/model` and resume at `write`.
   - Check the issue source before proposing `no_jira_steps` (section 7).
5. **LaTeX needs Linux.** The bootstrap installs TinyTeX for Linux x86_64. If
   the repository is not in WSL or on Linux (its path in `read_settings`),
   tell the user in one line that the PDF cannot be built until it is, and
   leave the build out of the checks.
6. Make sure `.agent/` is ignored in the main checkout: if
   `git check-ignore .agent/x` prints nothing, add `.agent/` to the file
   `git rev-parse --git-path info/exclude` names. Never to a committed file.
7. **Sources a stage can open.** `brief` and `prose-review` have no web
   access. Before `brief`, check that every source the prose must cite (a
   regulation, a standard, an RFC, vendor documentation) is in the
   repository where a stage can open it. If one is not, a `research` task
   can produce an evidence table for it. To add citations to the repository
   and write the section in one task, use `survey`. Otherwise mark the gap.
8. **Pinned commits.** For each code repository the prose describes, compare
   the commit you would pin with the tip of its default branch. When it is
   behind, say so in one line (how many commits) and ask which to pin.

### 2.1 Work from the backlog

The researcher can write the work as fichas in Tinto (a brainstorm, then
**Crear tareas**) instead of the start form. A ficha is one task.

1. `list_work_items` with `source: "backlog"`, `read_work_item` for each
   one the user selected, and `start_work_item` to admit it. Never
   `create_task` for a ficha: its criteria and images would be lost. Tinto
   names the task's key and branch; use that key wherever this guide says
   `<KEY>`.
2. A ficha's task starts with no flow. Choose it from what the ficha
   delivers, with the table at the top, and set it with `set_task_state`
   `flow` before you dispatch anything. A ficha that fits two flows, or
   none, is one blocking question. In the same call pass `read_dirs` with
   the task's `.agent/papers/<KEY>/` folder (section 4), `write_paths`, and
   the `repos` section 5 gives its flow (a protocol's or an experiment's
   code, the code the prose describes). Tinto takes `repos` once, before any
   stage ran: settle them first. A Tinto before 3.8.0 ignores `repos` there:
   when the task's `repos` stay empty after the call, a flow that needs
   them cannot run from this ficha. Tell the user in one line, and offer
   to start the work from the coordinator's start form instead.
3. Tinto starts no stage on a ficha's task of this mod: it waits for its
   flow. A task with a job of a built-in stage was started by a Tinto
   older than this mod expects: let the job end, set the flow, and continue
   from the flow's first stage. Its result is not a brief.
4. The ficha is the task's contract. Tinto gives every job the ficha and the
   folder with its approved images, so do not paste it. In the assignment,
   tell `brief` (or the flow's first stage) that the ficha's acceptance
   criteria are the task's, and tell the last review to check each one.
   Resolve the paper, section or experiment from the ficha's text as
   section 2 does from `Artículo` and `Encargo`; ask when it names none.
5. A ficha that needs more than one task (a section whose sources are
   missing, an experiment with no protocol) keeps its own task for the
   deliverable it names. Create the others with `create_task` and their
   `flow`, and block the ficha's task on them (section 3). A state of the
   art whose sources are missing is one `survey` task, not two.
6. A backlog task never has Jira steps: do not propose `no_jira_steps` for
   it or look its key up in Jira.

Tasks you create yourself (not from a ficha) always carry a `flow`, also in
a repository that takes work only from the backlog.

## 3. Cutting the work into tasks

Use the selected flow, the request and the paper's plan (`next_action`,
`blockers`, `experiments`) to identify the work. Create a task directly
when the target is clear. Ask when there are several plausible targets or
the work needs a split that changes what the user asked for.

- `research`: the sources one section or one topic needs.
- `protocol`: one experiment's preregistration.
- `experiment`: one preregistered experiment and the prose it supports.
  When a protocol task already exists, block the experiment on its merge.
  When it still needs to be designed, ask the user to start with Protocolo.
- `survey`: one state of the art, background or related work section and
  the sources it needs, when those are not yet in the bibliography. With
  the sources already verified in the repository, it is a `section`.
- `section`: one section, or one coherent revision. Never two papers in one
  task, never one section across tasks.

Keys are the paper's id plus a slug (`P02-threat-model`, `P02-bench-protocol`,
`P02-bench-run`), or the document's short name plus a slug without a paper
(`THESIS-ch2-intro`); `branch` follows the repository (`paper/p02/threat-model`).

**Adopting existing work.** A draft written without a brief is the current
text of a revision: the brief revises it, never takes it as a contract. A
task created without a flow takes one with `set_task_state` `flow`: its
`next_stage` then follows that flow, counting the stages it already passed.

**Order.** A task waits for what it uses, with `set_task_blocked`
`{"type": "task", "task": "<key>", "until": "merged"}`: an experiment for its
protocol, or a section for evidence from other tasks; the
abstract, introduction, discussion and conclusion for the sections they
summarise; two tasks that edit the same file, one for the other. When a
blocked task unblocks, request a `sync` before its first stage so its branch
has what merged. Work whose evidence does not exist and that no task will
produce is not created: tell the user what it waits on.

For evidence from a local research task, wait for `until: "delivered"` and
give the dependent task that research worktree's `resultados/` in `read_dirs`.
Pass the table's exact path to the stages that need the evidence.

## 4. Every task

- Before `create_task`, create the empty folder
  `<main checkout>/.agent/papers/<KEY>/` and pass it in `read_dirs`: it holds
  the brief you store.
- `create_task` with `flow`, `branch`, `write_paths` and `repos` (per flow,
  below). Give jobs each checkout's `path` as the task's `repos` shows it;
  never assume it.
- `set_task_state` with the repository's `checks` and any `setup` they
  need. For prose, also set the document build in `checks` and its PDF in
  `documents` when the deliverable has a build. Verify both are set on the
  task before dispatching `write`: approving repository settings alone
  does not select them. On an existing worktree, confirm the compiler is
  available where jobs run; a bootstrap added later does not prepare it:
  for a worktree created before the repository's bootstrap was set, propose
  the bootstrap command as `setup_add` and set it in the task's `setup`.
  When the build or its prerequisites are missing, surface the specific
  blocker and settle the setup in Tinto. A PDF compiled by the writer does
  not count as a saved Tinto version. For local research, choose only
  checks that apply to the table and leave `documents` empty.
- A check that fails because a program is missing (exit 127, `command not
  found`) is a setup problem, not a defect of the work: propose the missing
  setup with `propose_settings` and set it on the task. Never dispatch
  `write` for it.
- Every assignment opens with "Read and follow `MOD/stages/<file>.md`,
  section `<stage>`." (absolute path), then the task, then the intake notes.
  Never your own summary of the evidence, never "run the checks" (Tinto runs
  them), never permission to touch a file outside `write_paths`.
- The flow gives each task's `next_stage`. Route findings as described
  below, and use the task's flow for subsequent stages.
- After **three** rounds on a task without a pass, stop and ask the user.

## 5. The flows

### 5.1 `research`

`write_paths`: `resultados/fuentes.md`. Assign **local research** from
`stages/research.md` to both jobs. Give them the question in the user's words,
the references to verify, the requested evidence and any limits. `sources`
writes the UTF-8 table at that path in the task's worktree. Tinto attaches a
pinned copy of that exact file to `sources-review`. When the review returns
findings, run `sources` again to revise the table and send the new version to
review. If the task's saved `research` flow delivers through a PR or branch,
resume it as a **check** with its original bibliography and audit-trail
`write_paths`. Its historical delivery contract still applies.
Both have web access and search through the open APIs of
`MOD/references/sources.md`.

Two of those APIs work better with a free key: `OPENALEX_API_KEY` (search
in OpenAlex) and `S2_API_KEY` (Semantic Scholar: search, citation contexts,
passages, and the `asta` MCP server). A user with university access may
also save `ELSEVIER_API_KEY` (Scopus, and ScienceDirect's full text on the
university's network) and `ELSEVIER_INST_TOKEN` (that full text outside
it). Those two are not part of the notice below about missing keys.
The user saves them, and allows
`asta`, in Tinto: the repository's settings, **Mod**. Tinto then starts
these two stages with them; `read_settings` `mod.secrets` and `mod.tools`
say which are saved and allowed. Without them the stages fall back to the
sources that need none. Before the first `sources` of a batch, when a key
is not saved or `asta` not allowed, tell the user once, in one line, where
to set it; go on without waiting. Never ask for a key's value, in a
decision or in chat.

When Tinto shows «Resultado listo», point the researcher to **Abrir
resultado** on the task. Briefly report what the table establishes and any
gaps. For an older bibliography check, add `sources`' report to the pull
request body or the final commit message on the integration branch.

### 5.2 `protocol`

`write_paths`: the experiment's folder (for example
`research/experiments/EXP-P02-bench/**`) and the paper's manifest. `repos`:
the code repository at the commit the paper's manifest pins, so the protocol
is designed on the code it will run.

1. `protocol` (guide `stages/protocol.md`): the experiment's question and
   the code repository's checkout path (from the task's `repos`). It designs
   the experiment, fills the repository's template, writes the run entry
   point and lists the experiment in the paper's manifest. Its `handoff` is
   the Essentials plus any Questions for the user: ask those (section 6)
   while the review runs.
2. `methods-review`: the same inputs. Findings go back to `protocol`.
3. **Checkpoint**, once the review passed: the Essentials from its
   `handoff`, the protocol's path in `detail`. For example:

   ```
   Experimento EXP-P02-bench, para la RQ2 de P02:
   1. H1: firmar con ML-DSA-65 cuesta menos del doble que con ECDSA P-256 (se refuta si la mediana llega a 2×).
   2. Medida: latencia por firma, de latency.csv de cada ejecución.
   3. Muestra: 30 repeticiones de 1000 firmas, para un IC 95 % de ±5 %.
   4. Análisis: mediana con IC bootstrap; ninguna otra prueba.
   5. Se detiene tras 3 ejecuciones fallidas seguidas.
   Comando: make -C research/experiments/EXP-P02-bench run (unas 2 h).
   Si lo apruebas tal cual, se abre el PR; si cambias algo, se rehace el protocolo y se revisa otra vez.
   ```

   An answer that changes anything sends it back to `protocol` with the
   answer, then `methods-review`, then this checkpoint again.
4. Propose the run command with the checkpoint, so the user approves it with the protocol:
   `propose_settings` `qa_commands_add`, exactly as the protocol writes it.
   A command stage runs only a command of the repo's settings, and those may
   not run a script by relative path, name an absolute path or use `..`:
   that is why the protocol puts the run behind the repository's task runner.

The pull request body adds the essentials in a few lines. It merges (or is
integrated into the integration branch) before any run.

### 5.3 `experiment`

Create it with `repos`: `[{"repo": "<code repository>", "commit": "<the full
commit the protocol pins>", "role": "code the experiment runs"}]`. Before
`prepare`, check that the protocol is merged on the base (with an integration
branch: integrated into it, and the task starts from it) and its run command
is in `read_settings` `qa_commands` (else propose it as in 5.2 step 4).

`write_paths` follow the stage, so only Tinto's run writes raw results:

| Before dispatching | `write_paths` (`EXP` is the experiment's folder) |
|---|---|
| `prepare` | `EXP`'s manifest, protocol and run entry point |
| `run` | `EXP/results/**` |
| `analysis` | `EXP`'s manifest, `EXP/analysis/**`, and the paper's manifest if required |
| `write` | the brief's Target files |
| the commit | the combined lists |

1. `prepare` (guide `stages/experiment.md`): the experiment's folder and the
   code repository's path, commit and role.
2. `run`: `dispatch_job` with `role: "run"`, `command` exactly as in
   `qa_commands`, and `timeout_minutes` from the protocol's estimate plus
   half (at most 1440). Tinto runs it; no agent touches its output. If it
   fails, read `job_log`: a missing tool or service is the user's (one
   line); anything else goes to `prepare` as a deviation.
3. `analysis` (guide `stages/experiment.md`): the run folder to analyse.
   Use its successful handoff to give `brief` the protocol, exact run folder,
   completed manifest and analysis outputs in the same worktree. Treat any
   missing or inconsistent output as an experiment issue before scoping prose.
4. Continue with the shared prose stages in 5.4. Give `brief` the manuscript
   section or results report named in the request or paper plan. Use the
   repository's report convention when there is no manuscript target, or
   `EXP/analysis/results.md` when the repository has no convention. Cover
   each hypothesis, its result against the criterion, and any deviations.

Route an editorial finding to `write`, or to `brief` if it changes the
scope. Route an incorrect computation or figure back to `analysis` and
refresh the brief before the prose is revised and reviewed. For a methodology
error or a change to the experiment, dispatch `prepare` to document the
deviation, then `run` in a new run folder. Earlier runs stay untouched.
If the deviation changes a hypothesis, a measure or the analysis plan,
get the checkpoint from 5.2 after `prepare` and before `run`. Repeat the
downstream stages with the new evidence. Apply the same routing to findings
from the co-author and use 5.3's write paths for each dispatched stage.

The pull request includes the prose and its underlying evidence together.
Add one line per hypothesis with the observed value and whether it met the
criterion, and list the deviations.

Existing tasks whose saved flow ends in `results` finish that stage using
`stages/experiment.md` and Claude when there is no stage setting. To write
prose from such a run after it merges, start a Redacción task with the run
as evidence.

### 5.4 Shared prose stages

For `section` and `draft`, attach the code repositories the prose describes at
the commits its manifest pins or the researcher requests. When a presentation
or other older source supplies the argument, attach it separately and label
its purpose. For claims about the current implementation, pin and attach the
current agreed branch tip as implementation evidence, even when both inputs
come from the same repository. Give `brief` and `prose-review` both checkout
paths and commits. For `experiment`, use the run and analysis from
the preceding stages of the same task. For either flow, set `write_paths`
from the brief's Target files before `write`. Include the paper's manifest
only when the brief assigns a change to it. Expose the PDF in `documents`
when the prose is part of a document the repository builds.

1. `brief` (guide `stages/brief.md`): the section, revision or report, the
   paper and its manifest, the intake notes, and for a revision what must
   change and why, with paths and lines. That is the critique that motivates
   the revision, from the user, a supervisor, a co-author or an external
   reviewer: ask for it in the brainstorm when the request does not carry
   it. With none, say so in the assignment: the brief's design check is then
   the critique, and what it cannot fix comes back as questions. Never tell
   `brief` to keep the question, objectives or thesis statement unchanged
   unless the user said so. Its `handoff` is the brief: save it as
   `.agent/papers/<KEY>/brief.md`; if a template section is missing, dispatch
   `brief` again naming it. Record `set_task_state` `plan` from it (`what`
   from Task, `places` from Target, `risks` from Gaps, `out_of_scope` from
   Forbidden), with `plan_reason` when replacing an existing plan. Ask every
   question in its `findings` with `request_decisions` (section 1) before
   dispatching `write`, with the brief's option as the recommended one;
   never replace an answer with that option silently. Where section 1 lets
   you decide yourself, record the option you take as a non-blocking
   decision. Update the brief if answers change it.
2. `write`: paste the **full text of `MOD/stages/write.md` and
   `MOD/skills/krt-bicentennial-writer/SKILL.md`** into every writer prompt,
   including revisions and writer-model comparisons. Give the brief's absolute
   path and the absolute path to the skill folder so the writer can open its
   reference. Use the copy shipped with Papers for every agent. The skill
   guides prose; the brief and repository rules govern claims, evidence,
   gap markers, and scope. If the assignment is missing content, fix the
   brief. When `write` revises prose it wrote before, in a round, add one
   line: "Address only the round's items; change nothing else." Its first
   writing in a round another stage opened (a `survey` after
   `sources-review`) gets the whole brief instead, and one line: "The
   round's items are for the source stages: write the section from the
   brief."
3. `prose-review` (guide `stages/review.md`): the brief's path and the
   intake notes, plus the protocol, raw run and analysis paths for an
   experiment. Never dispatch it, or any review stage, while the task's
   checks fail on the current writing: fix the cause and `run_checks` until
   they pass. A round that failing checks opened stays open after a fix that
   changed files; it closes with the commit or the ready draft, so review
   once the checks pass, without waiting for it to close. Say in the assignment which review it is: the first
   review of a text is always the full checklist; only a later one is a
   "re-review in a round", with the round's items. Findings go back to
   `write`; one that starts with "Brief:" goes to `brief` first, then
   `write`. Findings about the experiment itself follow 5.3.

Changes a co-author asks for on the pull request go to `write`, or to `brief`
first when they change what the section claims.

### 5.5 `survey`

A state of the art in one task and one pull request: the bibliography
entries and the section that cites them.

`write_paths` follow the stage: the bibliography and audit trail files for
`sources`; the brief's Target files for `write`; the combined lists for the
commit.

1. `sources` (guide `stages/research.md`): say the work is a **survey**,
   and give the topic in the user's words, the paper's manifest path, the
   section the survey is for, and any limit the user set (years, venues,
   how many works). Its `handoff` ends with the source notes: save them as
   `.agent/papers/<KEY>/sources.md`. If a heading of their template is
   missing, dispatch `sources` again naming it.
2. `sources-review`: the same assignment and the notes' path. Findings go
   back to `sources`; save the notes again after each round.
3. Ask the notes' "Gaps and open questions" that change what the section
   claims (section 6); the rest are gaps for the brief.
4. `brief`, `write` and `prose-review` as in 5.4. Give `brief` and
   `prose-review` the notes' path: the notes and the bibliography are the
   evidence for what each source says, and a comparison with the paper is
   authorised only when the notes carry it. A `prose-review` finding that a
   source is missing or misread goes back to `sources`, then
   `sources-review`, before the brief is refreshed.

The pull request body adds the `sources` report (5.1) and, in two or three
lines, how the search was done: sources searched, date and criteria.

## 6. When to stop and ask

Ask, as section 1 says, when:

- evidence a claim needs is missing or contradicts the plan (drop the claim,
  mark a gap, or wait for an experiment);
- a section needs a source that is not in the bibliography (a `research`
  task first, or write without it and mark a gap);
- two readings of the evidence lead to different claims (each with its
  consequence);
- the work needs a research question, contribution or result the manifest
  does not list;
- an experiment needs data that may not be published or a tool the system
  lacks, or its results look wrong before analysis;
- three rounds failed (another writer model, Claude writes it as `write`
  with `agent: "claude"`, or the user takes it over).

## 7. Delivery

Local research completes when Tinto has the current result table, a passing
review of that file, and the task's applicable checks. Keep its worktree so
the researcher can open the table from the task.

A `draft` task delivers a local draft, never a pull request: Tinto offers
and accepts no commit, push or PR for it. Tinto closes it itself as
«Borrador listo» once `prose-review` passed on the latest writing, the
task's checks passed on that same writing and its PDF was saved from it,
whichever comes last. Until then its phase is `draft_pending` and says what
is `missing`: run the checks again, or fix why the PDF was not saved. Then
report the draft path, the PDF version (the task's `draft.versions`) and the
editorial verdict to the researcher; report a missing saved version or a
failed review separately from a successful build. The task and its worktree
stay for the next revision, which a new `write` starts; never archive it.
If the researcher wants the draft published, create a `section` task for
it.

For work taken from the article plan or requested directly, use
`no_jira_steps: true` so the merge completes delivery. If missing, include
it in the settings proposal. Only use Jira when the user gives a Jira issue
as the work source. Keep its issue key and follow Tinto's Jira steps for
that task. If `no_jira_steps` is active for a Jira-sourced batch, propose
`false` during intake. Tinto applies this setting to the whole repository,
so flag the impact if other batches in it are still delivering.

1. **Commit** once the last stage passed and the checks pass, in the
   repository's convention. For experiments, restore the combined write
   paths before committing. Briefs stay in `.agent/`.
2. **Push**, then **PR**: the repository's template, filled for this task,
   plus what section 5 adds per flow. Never mention briefs, stages, models
   or Delivery: the pull request is about the paper. The user picks the
   reviewing co-author in Tinto.
3. **Merge** once the co-author approved. Answer each review thread with
   `pr_reply` after its fix is pushed.
4. **Archive** the task once delivered.

### 7.1 Delivering into a branch, without pull requests

When `read_settings` shows an `integration_branch`, the researcher chose in
Tinto that every task delivers its commits onto that branch, with no pull
request. Tinto starts each task from it (`read_task` `integrate_into`), and
the task still works on its own branch until its push integrates it:

1. **Commit** as above, in the repository's convention. What section 5
   adds to a pull request body per flow (the `sources` report, the protocol
   essentials, one line per hypothesis, the deviations, how the search was
   done) goes in the body of the task's last commit message instead.
2. **Push**: that integrates the task into the branch and delivers it. Never
   ask for `pr`, `merge` or Jira steps: Tinto refuses them. A push refused
   with `target_moved` means another task integrated first: request a
   `sync`, wait for the checks to pass again, then the push. With the
   repository's autonomy for sync, Tinto does both itself.
3. A task blocked `until: "merged"` on another unblocks once that one is
   integrated; request its `sync` before its first stage, as section 3
   says.
4. Nobody reviews a pull request: the last review stage of the flow is the
   only review the work gets. Do not tell any stage that a co-author will
   review it.
5. **Archive** the task once delivered. Do not propose `no_jira_steps`: the
   task has no Jira steps.

When the repository's rules say a delivered task moves the paper on, the
task's last writing stage updates the manifest's plan fields. For prose,
give the exact fields and values in the brief's Manifest line.

## 8. Comparing writer models

Only when the user asks and names the models (`provider/model`, as
`opencode models` lists them). One task per model, keys `<KEY>-<model-slug>`,
the same brief saved in each task's folder. Run
`brief` on the first task; on the others, so their flow counts it, dispatch
`brief` with "Return the brief at `<path>` verbatim as your handoff; change
nothing." Each `write` gets `agent: "opencode"` and
its `model`; `prose-review` stays on Claude. Use the same pinned sources,
document path and build check across the tasks so Tinto can show their PDFs
in the same history. Run each to a passing review (with `draft`, until Tinto
says the draft is ready; otherwise stop before the commit), and report each model's saved version, rounds to pass,
unauthorised claims and citations the reviews found, the writer's tokens
(`usage`) and, if the user gives prices, cost per accepted section. The user
chooses which task goes on; the others are removed in Tinto.
