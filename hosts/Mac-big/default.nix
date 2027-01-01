# The Mac mini, the always-on machine Claude works on (#736): Claude Code's
# Remote Control server runs whenever naitokosuke is logged in, and the Mac
# stays reachable after sleep, a power cut or a freeze. FileVault stays on, so
# there is no automatic login; README.md has the steps that only work at the
# Mac and how to unlock it after a restart.
{ config, lib, ... }:

let
  inherit (config.naitokosuke) username homeDirectory githubDirectory;

  # launchd does not expand variables, so the PATH nix-darwin gives login
  # shells is filled in for the agent below.
  loginShellPath =
    lib.replaceStrings [ "$HOME" "$USER" ] [ homeDirectory username ]
      config.environment.systemPath;
in
{
  ## Always on
  # A macOS update restarts into the FileVault unlock screen, so updates are
  # installed by hand.
  power.sleep.computer = "never";
  power.restartAfterPowerFailure = true;
  power.restartAfterFreeze = true;
  system.defaults.SoftwareUpdate.AutomaticallyInstallMacOSUpdates = false;

  ## Remote Login
  # SSH for naitokosuke only, also to unlock FileVault after a restart.
  services.openssh.enable = true;
  services.openssh.allowUsers = [ username ];
  services.openssh.hostKeys = [
    {
      type = "rsa";
      path = "/etc/ssh/ssh_host_rsa_key";
    }
    {
      type = "ecdsa";
      path = "/etc/ssh/ssh_host_ecdsa_key";
    }
    {
      type = "ed25519";
      path = "/etc/ssh/ssh_host_ed25519_key";
    }
    {
      type = "ecdsa";
      bits = 384;
      path = "/etc/ssh/ssh_host_ecdsa_p384_key";
    }
  ];
  services.openssh.prependConfig = ''
    PasswordAuthentication no
    KbdInteractiveAuthentication no
  '';

  ## Remote Control server
  # `claude remote-control` in the repositories directory, restarted by launchd
  # whenever it exits, for example after about ten minutes without network.
  home-manager.users.${username} =
    { config, ... }:
    {
      launchd.agents.claude-remote-control = {
        enable = true;
        waitForNixStore = false;
        config = {
          ProgramArguments = [
            (lib.getExe config.programs.claude-code.finalPackage)
            "remote-control"
          ];
          WorkingDirectory = githubDirectory;
          EnvironmentVariables.PATH = loginShellPath;
          RunAtLoad = true;
          KeepAlive = true;
          StandardOutPath = "${homeDirectory}/Library/Logs/claude-remote-control.log";
          StandardErrorPath = "${homeDirectory}/Library/Logs/claude-remote-control.log";
        };
      };
    };
}
