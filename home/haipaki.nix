# haipaki turns Caps Lock into the Hyper key that home/dupin.nix binds:
# holding it adds ⌃⌥⌘ (without ⇧) to the keys pressed, and tapping it alone
# sends ⎋. It replaces the Hyperkey cask (#693) and is built from source here.
#
# Its home-manager module copies haipaki.app to ~/Applications and signs it
# with the certificate below, so the Accessibility permission survives
# rebuilds; a launchd agent starts it at login. The certificate is made once
# per Mac in Keychain Access, and Accessibility is granted by hand: both are in
# README.md. Without the certificate the app is signed ad hoc and macOS asks
# for Accessibility again after each update of haipaki. The module itself is
# imported in hosts/common/home-manager.nix.
{
  programs.haipaki = {
    enable = true;
    signing.identity = "haipaki local signing";
    # The defaults: ⌃⌥⌘, ⎋ on a tap of up to 200 ms.
  };
}
