# The Mac mini: everything comes from ../common, plus what keeps it running as
# the always-on machine Claude works on (#736).
{
  imports = [
    ./always-on.nix
    ./claude-remote-control.nix
    ./remote-login.nix
  ];
}
