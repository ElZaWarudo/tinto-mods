# Stage: plan a milestone

The repository's `AGENTS.md` wins over this guide. Read the whole bible
(`design/`) and every decision under `design/decisions/` first.

## `implementation`

Write `design/plan.md` by the template in `MOD/template/design/plan.md`,
from what the assignment gives: the slice the user chose and what they are
willing to cut.

1. **The slice**: what a player does from start to end, in three to five
   sentences. If it cannot be played alone, it is not a slice: say so in
   `findings` instead of planning it.
2. **Tasks**, in order, one row each: key, lane, what it delivers in one
   line, what it waits for. Keep each task to one thing (one mechanic, one
   character's sprites, one track).
   - Size assets for how they are made here: sprites with the tool
     `design/art.md` names (a text grid is for objects and small effects, never
     an animated character), sounds are simple waves. Plan a 16 or 32 pixel
     character, not a painted portrait.
   - A mechanic that needs an asset either waits for it or names the
     placeholder it is built against.
   - The last task is a mechanics task that puts every asset of the slice
     into the scene the player starts.
3. **Cut**: what the user asked for, or the bible implies, that this
   milestone leaves out, each with the reason.
4. When the assignment gives decisions to fold (a list of decision files or
   a `rejected.md`), move what still holds into the bible file it belongs
   to, in that file's own sections, and delete the decision files you
   folded. Never drop a rejection: a rejected direction stays in the bible.
5. In `handoff`: the number of tasks, and each choice you made that the user
   did not.

Invent nothing the user did not ask for: no extra mechanic, character or
level "to round it out".

## `review`

Findings are, each with its line:

- a task that delivers two things, or that no player or reviewer could name;
- a task that waits for nothing it needs, or needs something no task makes;
- an asset no scene uses by the end of the plan;
- something in the plan the user did not ask for;
- a decision folded with a different meaning, or dropped.
