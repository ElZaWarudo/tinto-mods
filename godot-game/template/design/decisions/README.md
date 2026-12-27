# Decisions

What each task settled, one file per task: `<lane>/<KEY>.md`, with `lane`
one of `game`, `story`, `art` or `audio`. Every task of a lane reads its
folder before it starts, so a later task builds on what was approved and
does not try again what was rejected. A file is added in the same pull
request as the work it describes, so a merged file is an approved one.

```markdown
# SPR-hero-run: the hero's colours and proportions

supersedes: none

## Settled

- What later tasks must keep, one line each: "The hero is 12 pixels tall in
  a 16 pixel frame, feet on the last row."

## Rejected on the way

- What was tried and why it was dropped, in the user's words where they
  said it: "A two-pixel outline: 'too heavy at this size'."
```

`supersedes` names the key of an earlier decision this one replaces, or
`none`. A planning task moves decisions into the bible files when they have
piled up, and deletes the files it moved.
