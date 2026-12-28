{
  programs.nix-plist-manager = {
    enable = true;
    options.applications.systemSettings = {
      appleIntelligenceAndSiri.siri.enable = false;
      privacyAndSecurity.appleAdvertising.personalizedAds = false;
    };
  };
}
