# Claude Code's Remote Control server, kept running while naitokosuke is
# logged in (#736), so Claude's project threads and sessions started from
# claude.ai or the Claude app run on this Mac.
#
# It is a login agent rather than a daemon: Claude Code keeps its sign-in in
# the login keychain, which is unlocked by logging in.
{ config, lib, ... }:

let
  inherit (config.naitokosuke) username homeDirectory githubDirectory;
  home = config.home-manager.users.${username};
  log = "${homeDirectory}/Library/Logs/claude-remote-control.log";
in
{
  home-manager.users.${username}.launchd.agents.claude-remote-control = {
    enable = true;
    config = {
      ## The server
      # Started where the repositories and their gwq worktrees are
      # (home/gwq.nix), so a session can reach any of them. That directory is
      # not a git repository, so the sessions share it (`same-dir`), and a
      # session makes its own worktree for its changes.
      ProgramArguments = [
        (lib.getExe home.programs.claude-code.finalPackage)
        "remote-control"
        "--spawn"
        "same-dir"
      ];
      WorkingDirectory = githubDirectory;

      ## PATH
      # launchd gives an agent only the base system PATH, so the server and its
      # hooks get the one a login shell has. launchd does not expand
      # variables, so $HOME and $USER are written out.
      EnvironmentVariables.PATH =
        lib.replaceStrings [ "$HOME" "$USER" ] [ homeDirectory username ]
          config.environment.systemPath;

      ## Kept running
      # The server exits after about ten minutes without network; launchd
      # starts it again, which brings its sessions back.
      RunAtLoad = true;
      KeepAlive = true;
      ThrottleInterval = 30;

      # Sessions build and test here, so the agent is not throttled as a
      # background job.
      ProcessType = "Interactive";

      StandardOutPath = log;
      StandardErrorPath = log;
    };
  };
}
