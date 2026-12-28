{ inputs, ... }:

{
  imports = [ inputs.nix-plist-manager.darwinModules.default ];

  programs.nix-plist-manager = {
    enable = true;
    options.applications.systemSettings.privacyAndSecurity.analyticsAndImprovements.shareMacAnalytics =
      false;
  };
}
