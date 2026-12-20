# AI agents add comments they were never asked for, so ai-cant-comment blocks
# new comments that Claude Code writes, through its user-level hooks, unless
# allowed.
# This repository writes a "why" comment on purpose (AGENTS.md), so it and its
# gwq worktrees (home/gwq.nix) are left out.
{
  config,
  ...
}:

let
  dotfiles = "${config.naitokosuke.githubDirectory}/dotfiles";
in
{
  programs.ai-cant-comment = {
    enable = true;
    settings.skip_repos = [
      dotfiles
      "${dotfiles}---*"
    ];
  };
}
