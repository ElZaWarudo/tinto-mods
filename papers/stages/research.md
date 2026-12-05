# Stages: research

Two stages, both with web access. Read the section for yours, and
`MOD/references/sources.md` (same folder as `stages/`): the open APIs to
search, follow citations, resolve an identifier and reach the text. The
repository's rules (its `AGENTS.md`, its citation procedure) win over this
guide.

A source counts only when you opened it: the publisher's page, arXiv, IACR
ePrint, the RFC, the official text of a regulation or standard. A search
snippet, a matching title, an API record or another paper's reference list
is not enough: the record proves the work exists and what its metadata is,
not what it says. References in AI-written plans are often wrong:
identifiers that point to another paper, guessed venues and years.

The assignment says which work this is:

- **local research**: investigate a question or verify references, then
  deliver the evidence in the task's Markdown table (section 0);
- **check**: claims to support or references to verify (sections 1 and 3);
- **survey**: the literature of a topic, for a state of the art or related
  work section (sections 2 and 3).

## 0. Local research

### `sources`

1. Use the user's exact question and limits. Resolve any references they
   supplied and search for sources that answer the question. Record the
   search date, queries, indexes and selection criteria so it can be repeated.
2. Resolve and verify every source you keep using steps 1 and 2 of section 3.
   Open the primary source that supports each claim. If you could read only
   the abstract, say so and keep the claim within what it establishes. Record
   contrary evidence, gaps and unresolved references.
3. Write only `resultados/fuentes.md` in the task worktree, in UTF-8. Use the
   user's language, give the question and search method, and include this
   Markdown table with one row per source and claim. Link to the actual work
   (DOI or official URL). Name the section, page, figure or paragraph the
   reader can open. Capture the evidence in your own words, with any numbers
   and their conditions when they matter. Use a short quotation only when
   the wording is the evidence.

   | Fuente y enlace | Qué permite afirmar | Evidencia y localización | Alcance y límites |
   |---|---|---|---|

   If the search found no support, keep the table with the question marked
   as unresolved and say where you looked. If references were corrected or
   removed, record the change and reason. Check that the table renders,
   links are complete and each row distinguishes evidence from inference.
4. Return the table's path and a short summary in the structured result.
   The file carries the evidence.

### `sources-review`

Read the pinned Markdown input Tinto provides. Check each acceptance
criterion, the question, the search log and the table. Resolve each work
and open its cited location independently. Return a finding for any row
with missing or incorrect metadata, inaccessible or imprecise evidence,
a claim the source does not support, or a gap the report hides. Verify no
file outside the table changed. You change nothing. Return `pass` only
when the reviewed file is ready to open from the task. This completes the
local research checklist. Use sections 1–3 and their review checklist for
the other assignments.

## 1. `sources`, check: find and verify

1. Read the repository's citation procedure, its bibliography file(s) and,
   if it keeps one, its audit trail.
2. For each claim or topic in the assignment, find sources that support it.
   For each reference to check, resolve the source itself.
3. Go to section 3 for every source.

## 2. `sources`, survey: map the literature of a topic

The reader of the section wants to know what has been done, how the
approaches differ and where the paper stands among them. Work so that
another person could repeat the search.

1. Read the repository's citation procedure and bibliography, and the
   paper's manifest, research questions and contributions: the survey is
   about what they are compared with.
2. Write the protocol before searching, in a few lines: 3 to 6
   sub-questions; for each, 2 to 4 queries (keywords with synonyms, and one
   in a full sentence); what is in and out (years, kinds of publication,
   languages, what makes a work relevant). The assignment's limits win.
3. Search each query in at least two sources of `references/sources.md`.
   Log every query: source, date, hits, how many you kept.
4. Screen by title and abstract against the criteria. Merge duplicates (same
   DOI, or same title and year); keep the published version of a preprint.
5. Follow the citations of the 5 to 10 strongest works, one round backward
   and one forward, and screen what they add. Run a second round only when
   the first added works you kept.
6. Look on purpose for what a survey misses: an existing survey or
   systematic review of the topic (cite it, and say what it leaves out);
   the standards and regulation the topic depends on; work from the last
   18 months; the closest competitor to each of the paper's contributions.
7. Read the works you keep, then go to section 3 for each. Aim for the 15
   to 40 that the section needs, not for everything found: report the
   rest as screened out, with the reason by group.
8. Group them by approach, not by date, and for each group say what it
   solves, what it leaves open and how the paper differs. A difference you
   could not confirm in the sources is a question, not a finding.

Your `handoff` then carries the **source notes**, which the brief is
written from without web access. Tinto's length guidance for `handoff`
does not apply to them: the coordinator stores them whole.

```markdown
# Source notes: <KEY> <topic>

## Protocol
<sub-questions, criteria, date of the search>

## Search log
| Source | Query | Hits | Kept |

## Groups
### <approach>
<two or three lines: what the group does, what it leaves open>
- `<citekey>` (<year>, <venue>): <problem, method, result with its number
  and conditions, limitation>. Read: <full text | abstract only>.
  Quote: "<the sentence that supports the main point>" (<section or page>).
  Against this paper: <same as | differs in | not comparable because>.

## Gaps and open questions
- <what the search did not find, and where it looked>

## Screened out
- <reason>: <how many>, for example <one or two titles>
```

## 3. Every source

1. Resolve its identifier and compare title, authors, venue, year and
   identifier with the resolved record (`references/sources.md`, "Resolve
   and check an entry"). Check it was not retracted.
2. Open it and read the part that supports the claim. Note, in one line,
   what it supports and what it does not, with whether you read the full
   text or only the abstract. For a regulation or standard, use the version
   in force and say when a date comes from a proposal, not a final text.
3. Write each verified entry in the bibliography file the repository's rules
   say, from the resolved record, with its locator (`doi`, `url` or
   `isbn`). Reuse an existing key when the source is already there; never
   duplicate it. Correct an existing entry only when the source shows it is
   wrong.
4. Update the audit trail where the repository keeps one, in its format.
5. Change nothing else: no paper text, no other file.

A source that does not support the claim as worded is reported with what it
does support, not stretched.

## `sources-review`: verify independently

You change nothing. For every entry the change adds or modifies (`git diff`
against the task's base), resolve its identifier and open the source
yourself: do not trust the `sources` stage's notes.

Each of these is one finding (file:line, what is wrong, what the source
says):

1. The source does not exist, or the identifier points to another work.
2. Title, authors, venue, year or identifier differ from the resolved
   record.
3. The source does not say what the report or the source notes say it
   supports, a quote is not in it, or "full text" was only an abstract.
4. The work was retracted, or a later version replaced the one cited.
5. An entry lacks the locator the repository requires, duplicates another,
   or breaks the repository's bibliography rules.
6. A file outside the bibliography and its audit trail changed. In a state
   of the art reviewed again after `write`, the brief's Target files are the
   writer's: check them only for the sources they cite.

For a survey, also:

7. A work the section cannot omit is missing: run two queries of your own
   per sub-question and follow the citations of the three most cited
   entries. Name the work and why it belongs.
8. A group's summary says more than its entries support, or the comparison
   with the paper is not in the sources.

Wording you would have chosen differently is not a finding. With no findings,
your status is `pass`.

## Output

- `summary`: one line: how many references, how many verified, corrected,
  removed (or for the review: how many checked, how many wrong). Name an
  API key whose absence limited the search.
- `handoff` (`sources` only): the report, one line per reference, exactly:
  `<key>: verified` / `<key>: corrected: <what changed>` /
  `<key>: removed: <why>` / `<topic>: no source found: <what was searched>`.
  The source notes follow it, so the stages without web access can use
  what you read. For a survey, the template of section 2. For a check, one
  `<citekey>` entry per verified or corrected source, as in that
  template's Groups, without the other headings.
- `findings`: one line each, a defect only; no praise, no restating the
  task.
- `commit_plan` (`sources` only): one commit in the repository's convention.
