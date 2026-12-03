// Starts work on a GitHub issue of the current repository: creates (or
// reopens) a worktree for it as a Herdr space and starts Claude there with
// the issue URL as the first prompt.
//
// usage: herdr-issue <issue number or URL>

import { existsSync } from "node:fs";
import { $ } from "bun";

const [issue] = process.argv.slice(2);
if (!issue) {
  console.error("usage: herdr-issue <issue number or URL>");
  process.exit(1);
}

const { number, title, url } = await $`gh issue view ${issue} --json number,title,url`.json();

// `<number>-<feature-name>`: the first words of the title without a
// Conventional Commits prefix such as `feat(scope)!:`.
const slug = title
  .toLowerCase()
  .replace(/^\w+(\(.*?\))?!?:\s*/, "")
  .replace(/[^a-z0-9]+/g, "-")
  .split("-")
  .filter(Boolean)
  .slice(0, 5)
  .join("-");
const branch = slug ? `${number}-${slug}` : `${number}`;

// The main checkout, even when run from another worktree. The checkout path
// follows the gwq layout (home/gwq.nix): `<repo>---<branch>` beside the clone.
const commonDir = (await $`git rev-parse --path-format=absolute --git-common-dir`.text()).trim();
const root = commonDir.replace(/\/\.git$/, "");
const path = `${root}---${branch}`;

// git rather than `herdr worktree create/open`, which would group the space
// under the repository's space (tree): `herdr workspace create --cwd` opens a
// top-level space of its own (flat, #648).
if (!existsSync(path)) {
  const exists =
    (await $`git -C ${root} show-ref --quiet refs/heads/${branch}`.nothrow()).exitCode === 0;
  await (exists
    ? $`git -C ${root} worktree add ${path} ${branch}`
    : $`git -C ${root} worktree add -b ${branch} ${path}`);
}
const { result } = await $`herdr workspace create --cwd ${path} --focus`.json();

await $`herdr agent start issue-${number} --kind claude --timeout 120000 --pane ${result.root_pane.pane_id} -- ${url}`;
