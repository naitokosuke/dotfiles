# haipaki turns Caps Lock into the Hyper key that home/dupin.nix binds:
# holding it adds ⌃⌥⌘ (without ⇧) to the keys pressed, and tapping it alone
# sends ⎋. It replaces the Hyperkey cask (#693) and is built from source here.
#
# Like Dupin, its home-manager module only declares the package and a launchd
# agent that starts the app from the Nix store at login; nothing runs at
# activation. The build is ad hoc signed, so macOS asks for Accessibility again
# after a switch that rebuilds haipaki (README.md). The module itself is
# imported in hosts/common/home-manager.nix.
{
  programs.haipaki = {
    enable = true;
    # The defaults: ⌃⌥⌘, ⎋ on a tap of up to 200 ms.
  };
}
