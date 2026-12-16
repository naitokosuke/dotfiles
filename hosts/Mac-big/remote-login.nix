# Remote Login (#736). On macOS 26 with Apple silicon, a FileVault Mac that
# restarted can be unlocked by typing an administrator's password over SSH,
# from another Mac on the same network.
#
# Nothing is opened to the internet: Remote Control only makes outbound
# connections.
{ config, ... }:

{
  services.openssh.enable = true;

  # Only naitokosuke, rather than every administrator.
  services.openssh.allowUsers = [ config.naitokosuke.username ];
}
