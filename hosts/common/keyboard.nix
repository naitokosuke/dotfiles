# Ctrl+Space and Ctrl+Option+Space switch the input source by default, so both
# hotkeys are disabled. Ctrl+Space then opens Dupin (home/dupin.nix), which
# takes it from editors and shells as well. Spotlight's Cmd+Space is disabled
# too: Dupin is the launcher.
{
  system.defaults.CustomUserPreferences = {
    "com.apple.symbolichotkeys" = {
      AppleSymbolicHotKeys = {
        # "Select the previous input source" (Ctrl+Space)
        "60" = {
          enabled = false;
        };
        # "Select the next source in the Input Menu" (Ctrl+Option+Space)
        "61" = {
          enabled = false;
        };
        # "Show Spotlight search" (Cmd+Space)
        "64" = {
          enabled = false;
        };
      };
    };
  };
}
