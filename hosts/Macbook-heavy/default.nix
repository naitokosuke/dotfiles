# The MacBook Air, the one host with Touch ID.
{ config, ... }:

{
  security.pam.services.sudo_local.touchIdAuth = true;

  system.defaults.NSGlobalDomain."com.apple.keyboard.fnState" = true;

  home-manager.users.${config.naitokosuke.username}.programs.nix-plist-manager.options.applications.systemSettings.trackpad.moreGestures =
    {
      notificationCenter = false;
      swipeBetweenFullScreenApplications = "Swipe Left or Right with Four Fingers";
    };

  programs.nix-plist-manager.options.applications.systemSettings.general.softwareUpdate.automaticallyInstallApplicationUpdatesFromTheAppStore =
    false;

  ## Display timeout
  # power.sleep.display cannot tell battery from power adapter.
  programs.nix-plist-manager.options.applications.systemSettings.lockScreen = {
    turnDisplayOffOnBatteryWhenInactive = "For 10 minutes";
    turnDisplayOffOnPowerAdapterWhenInactive = "For 30 minutes";
  };
}
