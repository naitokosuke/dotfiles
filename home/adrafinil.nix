# Adrafinil keeps the Mac awake only while an agent is working (#553).
{ lib, ... }:

let
  # Inside the app bundle, so it cannot come from the store.
  # /usr/local/bin/adrafinil is not used: the app only creates it
  # asynchronously at launch.
  cli = "/Applications/Adrafinil.app/Contents/Helpers/adrafinil";

  hook =
    {
      command,
      matcher ? null,
    }:
    [
      (
        {
          hooks = [
            {
              type = "command";
              inherit command;
            }
          ];
        }
        // lib.optionalAttrs (matcher != null) { inherit matcher; }
      )
    ];
  # stdin `session_id` wins over the env var, which is only the fallback.
  turn = op: "${cli} ${op} $CLAUDE_CODE_SESSION_ID --tool claude-code";
  # Keyed on the sub-agent's `agent_id` from stdin, so a backgrounded
  # sub-agent stays held after the parent turn's Stop.
  subagent = op: "${cli} ${op} --tool claude-code --subagent";
in
{
  naitokosuke.requiredCasks.adrafinil = "home/adrafinil.nix runs the Adrafinil CLI";

  # A copy of ClaudeCodeIntegration.swift at v1.7.0, as the app cannot write
  # the read-only settings.json. Commands must match upstream byte for byte:
  # Adrafinil recognises its hooks by command.
  programs.claude-code.settings.hooks = {
    UserPromptSubmit = hook { command = turn "acquire"; };
    Stop = hook { command = turn "release"; };
    # Esc-interrupt fires no Stop; this is a best-effort fast-path release.
    Notification = hook {
      command = turn "release";
      matcher = "idle_prompt";
    };
    SubagentStart = hook { command = subagent "acquire"; };
    SubagentStop = hook { command = subagent "release"; };
    # `/clear` and clear-context plan approval retire the session in-process
    # without a Stop: release the old id, and hold the new one whose plan
    # run skips UserPromptSubmit.
    SessionEnd = hook { command = turn "release"; };
    SessionStart = hook {
      command = turn "acquire";
      matcher = "clear";
    };
  };

  # Adrafinil only inspects ~/.claude.json, so Settings → Agents reports this
  # server as not installed.
  mcp-servers.settings.servers.adrafinil = {
    command = cli;
    args = [
      "mcp"
      "--tool"
      "claude-code"
    ];
  };
}
