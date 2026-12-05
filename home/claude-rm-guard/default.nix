# Blocks irreversible deletions and points the agent to gomi (./rm-guard.ts).
# The sandbox cannot tell deletion from the rename gomi relies on, so this has
# to be a hook.
{
  lib,
  pkgs,
  ...
}:

let
  rm-guard = pkgs.writeShellScript "claude-rm-guard" ''
    SHFMT=${lib.getExe pkgs.shfmt} exec ${lib.getExe pkgs.bun} ${./rm-guard.ts}
  '';
in
{
  programs.claude-code.settings.hooks.PreToolUse = [
    {
      matcher = "Bash|Monitor";
      hooks = [
        {
          type = "command";
          command = "${rm-guard}";
          timeout = 10;
        }
      ];
    }
  ];
}
