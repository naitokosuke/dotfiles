{
  config,
  pkgs,
  ...
}:

{
  programs.nh = {
    enable = true;
    darwinFlake = "${config.naitokosuke.githubDirectory}/dotfiles";
  };

  ## Updating the pins right away
  # The tack-update workflow updates the pins daily (#771). `nhup` starts it
  # without the cooldown, so an urgent update still goes through a pull request
  # and its checks (#898).
  home.packages = [
    pkgs.tack
    (pkgs.writeShellApplication {
      name = "nhup";
      runtimeInputs = [ config.programs.gh.package ];
      text = ''
        gh workflow run tack-update.yml --repo naitokosuke/dotfiles --ref main -f skip-cooldown=true
      '';
    })
  ];
}
