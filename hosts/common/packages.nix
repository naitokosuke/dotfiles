{ inputs, pkgs, ... }:

{
  # Only tools used outside any project; projects pin their own toolchain
  # (#550). Claude Code is absent on purpose: the only `claude` is the one
  # home/claude.nix installs.
  environment.systemPackages = with pkgs; [
    agent-browser
    bun
    naitokosuke.cclens
    dust
    fd
    naitokosuke.frog
    fzf
    naitokosuke.fxtwitter
    ghq
    gomi
    gwq
    idris2
    inputs.nib.packages.${stdenv.hostPlatform.system}.default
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
