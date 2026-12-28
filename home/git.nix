{
  config,
  ...
}:

{
  programs.git = {
    enable = true;
    ignores = [
      ".tours"
      ".DS_Store"
      "*.memo.local.md"
      "___naito___"
      ".claude/settings.local.json"
      # VS Code file-nesting dummy (vscode-settings explorer.fileNesting.patterns)
      "___config___"
      # Directory-level, so a repo can re-include it with "!.agents/" (#385).
      ".agents/"
    ];
    # The key must also be registered on GitHub as a signing key (README).
    signing = {
      format = "ssh";
      key = "${config.home.homeDirectory}/.ssh/id_ed25519.pub";
      signByDefault = true;
    };
    settings = {
      user = {
        name = config.naitokosuke.fullName;
        email = config.naitokosuke.email;
      };
      branch.sort = "-committerdate";
      # One worker per logical core.
      checkout.workers = 0;
      commit.verbose = true;
      core.editor = "vim";
      # Show non-ASCII (e.g. Japanese) filenames verbatim instead of octal escapes.
      core.quotepath = false;
      diff.algorithm = "histogram";
      fetch.prune = true;
      init.defaultBranch = "main";
      ghq.root = config.naitokosuke.srcDirectory;
      merge.conflictStyle = "zdiff3";
      pull.rebase = true;
      push.autoSetupRemote = true;
      rebase.autoStash = true;
      rerere.enabled = true;
      url."git@github.com:".insteadOf = "https://github.com/";
    };
  };
}
