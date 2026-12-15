# Runs `claude` under a Seatbelt profile that denies writes outside an
# allowlist, catching deletions the Bash hook cannot see (#460). Follows
# https://github.com/Warashi/cage.
{
  config,
  lib,
  pkgs,
  ...
}:

let
  home = config.home.homeDirectory;

  writable = [
    "/private/tmp"
    "${home}/.claude"
    "${home}/.claude.json"
    "${home}/.claude.json.backup"
    "${home}/.claude.json.lock"
    "${home}/.claude.lock"
    "${home}/Library/Keychains"

    "${home}/.gomi"
    "${home}/.local/share/gomi"

    # cclens writes its analysis store here, also when run from a session
    "${home}/.local/state/cclens"

    # ai-cant-comment's hooks run inside this sandbox and record grants here
    "${home}/.local/state/ai-cant-comment"

    "${home}/.cache"
    "${home}/Library/Caches"
    "${home}/.npm"
    "${home}/Library/pnpm"
    "${home}/.bun"
    "${home}/.cargo"
  ];

  # The regex rule admits gwq's sibling worktrees (`<main checkout>---<branch>`)
  # but not the main checkout itself.
  profile = pkgs.writeText "claude-sandbox.sb" ''
    (version 1)
    (import "system.sb")
    (allow default)
    (deny file-write*)
    (allow file-write* (regex #"^/private/var/folders/[^/]+/[^/]+/(C|T|0)($|/)"))
    (allow file-write* (literal "/dev/tty"))
    (allow file-write* (subpath (param "CWD")))
    (allow file-write* (subpath (param "GIT_COMMON_DIR")))
    (allow file-write* (regex (string-append "^" (param "MAIN_CHECKOUT_RE") "---[^/]+(/|$)")))
    ${lib.concatMapStrings (path: "(allow file-write* (subpath \"${path}\"))\n") writable}
  '';

  inherit (pkgs.llm-agents) claude-code;

  sandboxed = pkgs.writeShellApplication {
    name = "claude";
    runtimeInputs = [
      pkgs.git
      pkgs.sd
    ];
    # `$1` in the sd replacement is a capture group, not a shell variable
    excludeShellChecks = [ "SC2016" ];
    text = ''
      cwd=$(pwd -P)
      if git_common_dir=$(git rev-parse --path-format=absolute --git-common-dir 2>/dev/null); then
        git_common_dir=$(cd "$git_common_dir" && pwd -P)
        main_checkout=$(dirname "$git_common_dir")
      else
        git_common_dir=$cwd
        main_checkout=$cwd
      fi
      main_checkout_re=$(printf '%s' "$main_checkout" | sd '([.\\+*?()|\[\]{}^$])' '\\$1')

      exec /usr/bin/sandbox-exec \
        -f ${profile} \
        -D CWD="$cwd" \
        -D GIT_COMMON_DIR="$git_common_dir" \
        -D MAIN_CHECKOUT_RE="$main_checkout_re" \
        ${lib.getExe claude-code} "$@"
    '';
  };
in
{
  # Only bin/claude is replaced: home-manager reads `version` to pick its
  # plugin mechanism (#558).
  programs.claude-code.package = pkgs.symlinkJoin {
    inherit (claude-code) pname version meta;
    paths = [ claude-code ];
    postBuild = ''
      rm $out/bin/claude
      ln -s ${lib.getExe sandboxed} $out/bin/claude
    '';
  };
}
