{
  config,
  inputs,
  specialArgs,
  ...
}:

{
  home-manager.useGlobalPkgs = true;
  home-manager.useUserPackages = true;
  home-manager.backupFileExtension = "backup";

  ## Shared modules
  # The personal constants are evaluated again inside home-manager, so the
  # host's resolved values are passed in to keep overrides in sync.
  home-manager.sharedModules = [
    ../../modules/naitokosuke
    { inherit (config) naitokosuke; }
    inputs.mcp-servers-nix.homeManagerModules.default
    inputs.dupin.homeManagerModules.default
    inputs.haipaki.homeManagerModules.default
    inputs.gyaku.homeManagerModules.default
    inputs.ai-cant-comment.homeManagerModules.default
    inputs.nix-plist-manager.homeManagerModules.default
  ];

  ## The user's home
  # home-manager derives home.username / home.homeDirectory from users.users,
  # whose `home` defaults to null on nix-darwin (issue #321).
  users.users.${config.naitokosuke.username}.home = config.naitokosuke.homeDirectory;
  home-manager.users.${config.naitokosuke.username} = import ../../home;

  ## specialArgs
  # Home modules get the flake `inputs` (#324). nix-darwin's own modulesPath
  # must not shadow home-manager's.
  home-manager.extraSpecialArgs = removeAttrs specialArgs [ "modulesPath" ];
}
