# Zsh is the only shell: the login shell for IDE integrations and SSH, and
# the interactive shell in Ghostty. PATH comes from nix-darwin's /etc/zshenv
# (hosts/common/nix.nix).
{
  config,
  lib,
  ...
}:

let
  ## Nix-managed binaries stay out of Homebrew
  # Exported as HOMEBREW_FORBIDDEN_FORMULAE below, so `brew install` can never
  # shadow one of these with a Homebrew copy (Homebrew/brew#19939).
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

    ## jiyu's SSR CA variables
    # Sets NODE_EXTRA_CA_CERTS and the like so SSR in dev servers trusts jiyu's
    # local CA. It lives in .zshenv so non-interactive shells get it too;
    # `jiyu init` cannot write the file here because home-manager owns it.
    # `jiyu doctor` finds the line by its trailing comment, so keep it as is.
    envExtra = ''
      [ -r "$HOME/.local/share/jiyu/ssr/hook.zsh" ] && . "$HOME/.local/share/jiyu/ssr/hook.zsh" # added by jiyu init (SSR CA variables)
    '';

    ## Aliases and helpers
    # `cpwd` copies the current directory to the clipboard, `mkcd` makes a
    # directory and enters it, and a new terminal opened in $HOME starts in the
    # ghq directory unless VS Code opened it.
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

      # A new terminal starts in the ghq directory unless VS Code opened it or
      # it was opened somewhere other than $HOME, such as the worktree pane
      # herdr-issue or rex-issue opens (#646).
      if [[ $PWD == "$HOME" && -z $VSCODE_GIT_IPC_HANDLE && $TERM_PROGRAM != vscode ]]; then
        cd ${lib.escapeShellArg config.naitokosuke.githubDirectory}
      fi
    '';
  };
}
