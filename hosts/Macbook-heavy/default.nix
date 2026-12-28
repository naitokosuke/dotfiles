# The MacBook Air, the one host with Touch ID.
{
  security.pam.services.sudo_local.touchIdAuth = true;

  ## Display timeout
  # power.sleep.display cannot tell battery from power adapter.
  programs.nix-plist-manager.options.applications.systemSettings.lockScreen = {
    turnDisplayOffOnBatteryWhenInactive = "For 10 minutes";
    turnDisplayOffOnPowerAdapterWhenInactive = "For 30 minutes";
  };
}
