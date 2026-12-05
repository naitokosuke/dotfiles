---
name: start-issue-rex
description: Hands a GitHub issue off to `rex-issue`, which opens a dedicated worktree as a Rex session and starts a fresh Claude session there. Invoke instead of start-issue when you run inside Rex (`REX_BLOCK` is set) and are asked to start, implement or work on an issue (a number like #123 or an issue URL), before creating a branch or editing anything. Don't branch in the current checkout — load this skill first.
---

# start-issue-rex: start an issue with `rex-issue`

Work on an issue happens in its own worktree, not in the checkout you are in.
`rex-issue` creates (or reopens) the worktree `<repo>---<number>-<slug>`, opens it as a Rex session of its own and starts Claude there with the issue URL as the first prompt.
It is the Rex counterpart of `herdr-issue` used by the start-issue skill.

## Already in the issue's worktree

`rex-issue` starts Claude with the issue URL, so the new session meets this skill too.
Check the current branch first:

```sh
git branch --show-current
```

If it is `<number>` or starts with `<number>-`, you are the session `rex-issue` started: skip the hand-off and work on the issue here.

## Hand off

Otherwise, from a checkout of the issue's repository, run:

```sh
rex-issue <number or URL>
```

Then stop: report the branch and that a new Claude session has the issue in the Rex session named after the branch, and leave the work to it.
Don't create a branch, edit files or commit in the current checkout.

`rex-issue` also switches Rex.app to the new session, which needs Remote Control (Settings > General).
When it is off, `rex-issue` still succeeds and prints a note: pass that on so the user switches to the session themselves.

If `rex-issue` fails, show its error and ask how to proceed rather than falling back to branching here.
