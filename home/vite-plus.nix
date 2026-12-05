# Without system_first, vp downloads its own Node instead of using the one on
# PATH (#413).
{ pkgs, ... }:

let
  jsonFormat = pkgs.formats.json { };
in
{
  xdg.configFile."vite-plus/config.json".source = jsonFormat.generate "vite-plus-config.json" {
    shimMode = "system_first";
  };
}
