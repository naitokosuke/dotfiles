{
  config,
  pkgs,
  ...
}:

let
  flake = "${config.naitokosuke.githubDirectory}/dotfiles";

  # The tack pins are updated daily by the tack-update workflow (#771); these
  # update it right away. nhup switches and nhu only builds; a lock that does
  # not build is never pushed (#629). The pull keeps the push on the remote's
  # latest commit (#655). What they build goes to the Cachix cache, so the
  # other Mac substitutes it. The user is not trusted (#560), so cachix
  # watches the whole store rather than registering a post-build hook.
  mkUpdate =
    name: action:
    pkgs.writeShellApplication {
      inherit name;
      runtimeInputs = [
        config.programs.nh.package
        pkgs.cachix
        pkgs.git
        pkgs.tack
      ];
      text = ''
        cd ${flake}
        git pull --ff-only
        tack update
        cachix watch-exec --watch-mode store naitokosuke-dotfiles -- nh darwin ${action} "$@"
        git commit -m "chore: update tack pins" .tack/pins.lock.json
        git push
      '';
    };
in
{
  programs.nh = {
    enable = true;
    darwinFlake = flake;
  };

  home.packages = [
    pkgs.tack
    (mkUpdate "nhup" "switch")
    (mkUpdate "nhu" "build")
  ];
}
