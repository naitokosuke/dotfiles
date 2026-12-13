# `home.username` and `home.homeDirectory` come from users.users
# (hosts/common/home-manager.nix).
{
  imports = [
    ./adrafinil.nix
    ./atuin.nix
    ./claude-rm-guard
    ./claude-sandbox.nix
    ./claude.nix
    ./direnv.nix
    ./dupin.nix
    ./gh.nix
    ./ghostty.nix
    ./git.nix
    ./gomi.nix
    ./gwq.nix
    ./herdr.nix
    ./hyperkey.nix
    ./mcp.nix
    ./nh.nix
    ./playwright.nix
    ./required-casks.nix
    ./rex.nix
    ./ssh.nix
    ./starship.nix
    ./vite-plus.nix
    ./vscode.nix
    ./zoxide.nix
    ./zsh.nix
  ];

  home.stateVersion = "25.05";
}
