{
  config,
  pkgs,
  ...
}:

let
  flake = "${config.naitokosuke.githubDirectory}/dotfiles";

  # flake.lock is updated daily by the flake-update workflow (#771); these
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
      ];
      text = ''
        git -C ${flake} pull --ff-only
        cachix watch-exec --watch-mode store naitokosuke-dotfiles -- nh darwin ${action} -u "$@"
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
