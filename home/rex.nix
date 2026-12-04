# Rex is a terminal and multiplexer on libghostty (#635). The app is a cask
# (hosts/common/homebrew.nix); only its Lua config is managed here. The file
# is a read-only link into the store, so it changes only through this
# repository. The server does not watch it: run `rex config reload` after a
# rebuild.
{
  xdg.configFile."rex/init.lua".source = ./rex/init.lua;
}
