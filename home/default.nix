# `home.username` and `home.homeDirectory` come from users.users
# (hosts/common/home-manager.nix).
{
  imports = [
    ./adrafinil.nix
    ./ai-cant-comment.nix
    ./atuin.nix
    ./claude-rm-guard
    ./claude.nix
    ./direnv.nix
    ./dupin.nix
    ./gh.nix
    ./ghostty.nix
    ./git.nix
    ./gomi.nix
    ./gwq.nix
    ./gyaku.nix
    ./haipaki.nix
    ./herdr.nix
    ./mcp.nix
    ./nh.nix
    ./playwright.nix
    ./pnpm.nix
    ./privacy.nix
    ./required-casks.nix
    ./rex.nix
    ./ssh.nix
    ./starship.nix
    ./vscode.nix
    ./zoxide.nix
    ./zsh.nix
  ];

  home.stateVersion = "25.05";
}
