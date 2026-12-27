# Stages: story

The repository's `AGENTS.md` wins over this guide. Read
`design/narrative.md`, every file in `design/decisions/story/` and the story
files next to the ones you are given before anything else. The story's format, folder and compile command are in
the intake notes of your assignment.

Always:

- `design/narrative.md` and the decisions are canon. A line that contradicts
  them is wrong, even when it reads better.
- You never edit `design/narrative.md`. What your scene adds to canon goes in
  your decision file, `design/decisions/story/<KEY>.md`, by
  `design/decisions/README.md` (create the folder when it is missing).
- Every character speaks in the voice canon gives them. When a character has
  no voice entry yet, write one in your decision file and list it in
  `handoff`.
- A variable is declared in canon before a line reads or sets it. Use the
  ones the assignment allows; declare a new one in your decision file.
- Write what the player reads or hears. Stage directions belong in the
  format's comments or tags, never in a line.

## `story-write`

1. Write the scene or beat the assignment names, in the repository's story
   format, in the files it names.
2. Every choice leads somewhere: no option that ends in nothing, no passage
   nothing reaches. Every path through the scene ends in the plot state the
   assignment gives, or in a different state the assignment allows.
3. Keep a choice's text to what the player would say or do, and make its
   consequence follow from it. Never offer two options that lead to the same
   lines with different labels.
4. Run the format's compile or lint command from the intake notes and fix
   what it reports.
5. Write your decision file: the plot state the scene leaves, new
   variables, new facts about the world or a character.
6. In `handoff`: the files written, each path through the scene in one line
   (choices taken → state it ends in), what your decision file adds to canon, and
   under Questions anything only the user can settle.

## `story-review`

You change nothing. Read the scene as a player would, every path, then
against canon. Findings are defects, each with its file and line:

- **Continuity:** a line that contradicts canon, an earlier scene, or
  another path of the same scene.
- **Voice:** a line a character would not say, with the entry it
  breaks.
- **Structure:** a dead end, an unreachable passage, a variable read before
  any path sets it, a path that ends in a state the assignment does not
  allow.
- **Canon:** a fact the scene establishes that its decision file does not
  record.

Taste is not a finding: a line you would have written differently stays as
it is. Pass when no finding remains, and list in `addressed` the paths you
walked.
