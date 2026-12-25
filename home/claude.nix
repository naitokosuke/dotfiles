# settings.json, CLAUDE.md, the rules and the skills are read-only store
# symlinks, so runtime edits are not persisted.
{
  inputs,
  pkgs,
  ...
}:

{
  naitokosuke.requiredCasks.visual-studio-code = "home/claude.nix runs `code` in its plan hook";

  programs.claude-code.enable = true;
  programs.claude-code.package = pkgs.llm-agents.claude-code;

  programs.claude-code.settings = {
    theme = "dark-daltonized";
    verbose = false;
    preferredNotifChannel = "auto";
    shiftEnterKeyBindingInstalled = true;
    editorMode = "normal";
    spinnerVerbs = {
      mode = "replace";
      verbs = [
        "考え中"
        "深く考え中"
        "実装中"
        "リファクタリング中"
        "調査中"
      ];
    };
    hasUsedBackslashReturn = true;
    autoCompactEnabled = true;
    diffTool = "auto";
    # The binary is in the store, so it must not update itself (#485).
    env = {
      DISABLE_AUTOUPDATER = "1";
      DISABLE_INSTALLATION_CHECKS = "1";
    };
    todoFeatureEnabled = true;
    messageIdleNotifThresholdMs = 60000;
    autoConnectIde = false;
    autoInstallIdeExtension = true;
    checkpointingEnabled = true;
    cleanupPeriodDays = 7;
    # curl / wget are denied in favour of WebFetch with an explicit domain.
    permissions = {
      blockWritesOutsideWorkingDirectories = true;
      deny = [
        "Edit(~/.local/state/ai-cant-comment/**)"

        "Bash(perl:*)"
        "Bash(python:*)"
        "Bash(python3:*)"

        "Read(.env)"
        "Read(.env.*)"
        "Read(./secrets/**)"
        "Read(**/credentials.json)"
        "Read(~/.ssh/**)"
        "Read(~/.aws/**)"
        "Read(~/.gnupg/**)"

        "Bash(rm -rf /:*)"
        "Bash(rm -rf ~:*)"
        "Bash(rm -rf ~/:*)"

        "Bash(git push --force:*)"
        "Bash(git push -f:*)"
        "Bash(git push * --force:*)"
        "Bash(git push * -f:*)"

        "Bash(curl:*)"
        "Bash(wget:*)"
      ];
    };
    # Opens the newest plan in VS Code before it is approved.
    hooks = {
      PreToolUse = [
        {
          matcher = "ExitPlanMode";
          hooks = [
            {
              type = "command";
              command = ''plan=$(ls -t ~/.claude/plans/*.md 2>/dev/null | head -1); [ -n "$plan" ] && code "$plan" || true'';
              timeout = 5;
            }
          ];
        }
      ];
    };
  };

  programs.claude-code.context = ./claude-context/CLAUDE.md;
  programs.claude-code.rulesDir = ./claude-context/rules;
  # Joined, so home-manager still links file by file and leaves room for the
  # MCP plugin it installs into the same directory.
  programs.claude-code.skills = pkgs.symlinkJoin {
    name = "claude-skills";
    paths = [
      "${inputs.skill-skill-skill}/.claude/skills"
      ./claude-skills
    ];
  };
}
