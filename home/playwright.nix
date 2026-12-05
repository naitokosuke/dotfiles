# macOS purges ~/Library/Caches/ms-playwright under disk pressure (#476).
{ config, ... }:

let
  browsersPath = "${config.xdg.cacheHome}/ms-playwright";
in
{
  home.sessionVariables.PLAYWRIGHT_BROWSERS_PATH = browsersPath;
}
