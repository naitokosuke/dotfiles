# The MacBook Air, the one host with Touch ID.
{
  config,
  lib,
  pkgs,
  ...
}:

let
  inherit (config.naitokosuke) username homeDirectory;
in
{
  security.pam.services.sudo_local.touchIdAuth = true;

  ## pnpm store
  # Weekly, after the Nix store jobs in hosts/common/nix.nix (#828). Only this
  # host for now.
  home-manager.users.${username}.launchd.agents.pnpm-store-prune = {
    enable = true;
    waitForNixStore = false;
    config = {
      ProgramArguments = [
        (lib.getExe' pkgs.naitokosuke.vite-plus "pnpm")
        "store"
        "prune"
      ];
      StartCalendarInterval = [
        {
          Weekday = 0;
          Hour = 5;
          Minute = 0;
        }
      ];
      StandardOutPath = "${homeDirectory}/Library/Logs/pnpm-store-prune.log";
      StandardErrorPath = "${homeDirectory}/Library/Logs/pnpm-store-prune.log";
    };
  };

  ## Application firewall
  # Signed software may still accept connections. Only this host for now:
  # Mac-big is reached over SSH and Remote Control, which need checking first
  # (#827).
  networking.applicationFirewall = {
    enable = true;
    allowSigned = true;
    allowSignedApp = true;
  };
}
