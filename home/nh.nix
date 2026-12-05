{
  config,
  pkgs,
  ...
}:

let
  flake = "${config.naitokosuke.githubDirectory}/dotfiles";

  # nhup switches and nhu only builds; a lock that does not build is never
  # pushed (#629). The pull keeps the push on the remote's latest commit
  # (#655).
  mkUpdate =
    name: action:
    pkgs.writeShellApplication {
      inherit name;
      runtimeInputs = [
        config.programs.nh.package
        pkgs.git
      ];
      text = ''
        git -C ${flake} pull --ff-only
        nh darwin ${action} -u "$@"
        git -C ${flake} add .
        git -C ${flake} commit -m "Update flake.lock"
        git -C ${flake} push
      '';
    };
in
{
  programs.nh = {
    enable = true;
    darwinFlake = flake;
  };

  home.packages = [
    (mkUpdate "nhup" "switch")
    (mkUpdate "nhu" "build")
  ];
}
