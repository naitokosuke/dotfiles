{ pkgs, ... }:

{
  # Only tools used outside any project; projects pin their own toolchain
  # (#550). Claude Code is absent on purpose: the only `claude` is the one
  # home/claude.nix installs.
  environment.systemPackages = with pkgs; [
    agent-browser
    bun
    naitokosuke.cclens
    (devenv.override {
      nixVersions = nixVersions // {
        nixComponents_git = nixVersions.nixComponents_git.overrideScope (_: _: { inherit libgit2; });
      };
    })
    dust
    fd
    naitokosuke.frog
    fzf
    naitokosuke.fxtwitter
    ghq
    gomi
    gwq
    herdr
    idris2
    nixd
    oxfmt
    naitokosuke.playwright-cli
    ripgrep
    sd
    tree
    uv
    vim
    naitokosuke.vite-plus
  ];
}
