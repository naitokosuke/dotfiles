// Starts work on a GitHub issue of the current repository: creates (or
// reopens) a worktree for it as a Herdr space and starts Claude there with
// the issue URL as the first prompt.
//
// usage: herdr-issue <issue number or URL>

import { $ } from "bun";
import { issueWorktree } from "./worktree.ts";

const { number, url, path } = await issueWorktree("herdr-issue");

// git rather than `herdr worktree create/open`, which would group the space
// under the repository's space (tree): `herdr workspace create --cwd` opens a
// top-level space of its own (flat, #648).
const { result } = await $`herdr workspace create --cwd ${path} --focus`.json();

await $`herdr agent start issue-${number} --kind claude --timeout 120000 --pane ${result.root_pane.pane_id} -- ${url}`;
