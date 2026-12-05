// Starts work on a GitHub issue of the current repository: creates (or
// reopens) a worktree for it as a Rex session and starts Claude there with
// the issue URL as the first prompt.
//
// usage: rex-issue <issue number or URL>

import { $ } from "bun";
import { issueWorktree } from "./worktree.ts";

const { url, branch, path } = await issueWorktree("rex-issue");

// `claude` runs through the login shell's environment, so it is the
// sandboxed one from home/claude-sandbox.nix.
const { session_id } = await $`rex new ${branch} --cwd ${path} --json -- claude ${url}`.json();

// Showing the session in the app is a client action, which Rex.app refuses
// unless Remote Control is on; the session runs either way.
const shown = await $`rex do session.select session_id=${session_id}`.nothrow().quiet();
if (shown.exitCode !== 0) {
  console.error(`rex-issue: session ${branch} started; switch to it in Rex.app`);
  console.error(shown.stderr.toString().trim());
}
