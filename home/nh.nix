{
  config,
  ...
}:

{
  # flake.lock is updated by the flake-update workflow, not here (#771).
  programs.nh = {
    enable = true;
    darwinFlake = "${config.naitokosuke.githubDirectory}/dotfiles";
  };
}
