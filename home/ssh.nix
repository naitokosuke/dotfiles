# Private or machine-local hosts live in ~/.ssh/config.d/, outside this
# repository.
{ config, ... }:

{
  programs.ssh = {
    enable = true;

    enableDefaultConfig = false;

    includes = [ "config.d/*" ];

    settings."github.com" = {
      AddKeysToAgent = true;
      UseKeychain = true;
      IdentityFile = "${config.home.homeDirectory}/.ssh/id_ed25519";
      IdentitiesOnly = true;
    };
  };
}
