# Rex does not watch its config: run `rex config reload` after a rebuild.
# `rex` comes from the cask, so rex-issue takes it from PATH (#659).
{
  config,
  lib,
  pkgs,
  ...
}:

{
  xdg.configFile."rex/init.lua".source = ./rex/init.lua;

  # Rex keeps what its Settings window sets in com.superlogical.rex.plist,
  # not in init.lua, so pin it here to share it between Macs (#680).
  # Runtime state in the same file (window frames, sync servers,
  # activity history, onboarding flags) stays unmanaged.
  targets.darwin.defaults."com.superlogical.rex" = {
    # Settings > Terminal > Typography > Font size (12 pt by default).
    # cmd+= and cmd+- write the same key, and the next switch resets it (#670).
    "Workspace.terminalFontPointSize" = 16;

    "Workspace.appearance" = "system";
    "Workspace.lightThemeID" = "merino-light";
    "Workspace.darkThemeID" = "merino-dark";

    "Workspace.tabStyle" = "vertical";
    "Workspace.tabIconTintMode" = "off";
    "Workspace.sidebarPosition" = "right";
    "Workspace.sidebarCollapsed" = false;
    "Workspace.sidebarShowsActivity" = false;
    "Workspace.activityGrouping" = "priority";

    "rex.agents.names-sessions" = false;

    # Settings > General > Remote Control, off when the key is absent.
    # rex-issue needs it to switch Rex.app to the new session (#683).
    "rex.client.remoteControl" = true;

    "rex.server.run-mode" = "bundled";
    "rex.server.automatic-restart-enabled" = true;
    "rex.server.block-plugin-reload-enabled" = false;

    # Sparkle's auto-update choice, asked on first launch.
    SUEnableAutomaticChecks = true;
    SUAutomaticallyUpdate = true;
  };

  home.packages = [
    (pkgs.writeShellApplication {
      name = "rex-issue";
      runtimeInputs = [
        config.programs.gh.package
        pkgs.git
      ];
      text = ''
        exec ${lib.getExe pkgs.bun} ${./issue}/rex.ts "$@"
      '';
    })
  ];
}
