# The MacBook Air, the one host with Touch ID.
{ inputs, ... }:

{
  imports = [ inputs.nix-plist-manager.darwinModules.default ];

  security.pam.services.sudo_local.touchIdAuth = true;

  ## Display timeout
  # power.sleep.display cannot tell battery from power adapter.
  programs.nix-plist-manager = {
    enable = true;
    options.applications.systemSettings.lockScreen = {
      turnDisplayOffOnBatteryWhenInactive = "For 10 minutes";
      turnDisplayOffOnPowerAdapterWhenInactive = "For 30 minutes";
    };
  };
}
