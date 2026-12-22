{
  config,
  lib,
  ...
}:

let
  # So `brew install` never shadows a Nix binary (Homebrew/brew#19939).
  homebrewForbiddenFormulae = [
    "bun"
    "claude"
    "deno"
    "fd"
    "fzf"
    "gh"
    "git"
    "node"
    "npm"
    "pip"
    "pnpm"
    "python"
    "python3"
    "ripgrep"
    "vim"
    "yarn"
  ];
in
{
  home.sessionVariables = {
    EDITOR = "vim";
    HOMEBREW_FORBIDDEN_FORMULAE = lib.concatStringsSep " " homebrewForbiddenFormulae;
  };

  programs.zsh = {
    enable = true;
    autocd = true;

    # Written here because home-manager owns .zshenv. `jiyu doctor` finds the
    # line by its trailing comment.
    envExtra = ''
      [ -r "$HOME/.local/share/jiyu/ssr/hook.zsh" ] && . "$HOME/.local/share/jiyu/ssr/hook.zsh" # added by jiyu init (SSR CA variables)
    '';

    shellAliases = {
      l = "ls";
      la = "ls -la";
      ll = "ls -l";
      ":q" = "exit";
      cl = "clear";
      cpwd = "pwd | pbcopy";
    };
    initContent = ''
      mkcd() {
        mkdir -p "$1" && cd "$1"
      }

      if [[ $PWD == "$HOME" && -z $VSCODE_GIT_IPC_HANDLE && $TERM_PROGRAM != vscode ]]; then
        cd ${lib.escapeShellArg config.naitokosuke.githubDirectory}
      fi
    '';
  };
}
