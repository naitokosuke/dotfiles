# gyaku reverses mouse wheel scrolling while the trackpad keeps the natural
# scrolling set in hosts/common/nsglobaldomain.nix. It replaces the Scroll
# Reverser cask (#717), whose per-device settings cannot be declared, and is
# built from source here.
#
# Like haipaki, its home-manager module only declares the package and a launchd
# agent that starts the app from the Nix store at login; nothing runs at
# activation. The build is ad hoc signed, so macOS asks for Accessibility again
# after a switch that rebuilds gyaku (README.md); .tack/pins.toml keeps it off our
# nixpkgs so that happens only when gyaku changes. The module itself is imported
# in hosts/common/home-manager.nix.
{
  programs.gyaku = {
    enable = true;
    # The defaults: a wheel scrolls the classic way, trackpads and the Magic
    # Mouse stay as macOS sets them, and horizontal follows vertical.
  };
  launchd.agents.gyaku.waitForNixStore = false;
}
