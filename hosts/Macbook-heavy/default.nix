# The MacBook Air, the one host with Touch ID.
{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:

let
  inherit (config.naitokosuke) username homeDirectory;
in
{
  imports = [ inputs.nix-plist-manager.darwinModules.default ];

  security.pam.services.sudo_local.touchIdAuth = true;

  ## Text input and hot corners
  system.defaults.NSGlobalDomain = {
    NSAutomaticCapitalizationEnabled = false;
    NSAutomaticPeriodSubstitutionEnabled = false;
  };
  # 1 is "disabled"; macOS defaults this corner to Quick Note.
  system.defaults.dock.wvous-br-corner = 1;

  ## Display timeout
  # power.sleep.display cannot tell battery from power adapter.
  programs.nix-plist-manager = {
    enable = true;
    options.applications.systemSettings.lockScreen = {
      turnDisplayOffOnBatteryWhenInactive = "For 10 minutes";
      turnDisplayOffOnPowerAdapterWhenInactive = "For 30 minutes";
    };
  };

  ## pnpm store
  # Weekly, after the Nix store jobs in hosts/common/nix.nix (#828). Only this
  # host for now. The version is pinned because the shim's own default predates
  # 12.19, the first to clear the clone cache that fills the store on macOS.
  home-manager.users.${username}.launchd.agents.pnpm-store-prune = {
    enable = true;
    waitForNixStore = false;
    config = {
      ProgramArguments = [
        (lib.getExe' pkgs.naitokosuke.vite-plus "vp")
        "env"
        "exec"
        "--package-manager"
        "pnpm@12.31.0"
        "pnpm"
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
