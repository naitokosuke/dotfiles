# Holds back input commits younger than the cooldown in the tack-update
# workflow (#771). `tack update` cannot wait for a minimum age, so each updated
# `github:` input is locked to the commit its branch was at when the cooldown
# started. The age is the time GitHub recorded for the push, as commit dates
# say nothing about it (#847).
#
# `old` is the lock before `tack update`, `cutoff` an ISO 8601 timestamp, and
# `activity` a directory with one `<input>.json` per updated input, holding the
# pages of `gh api repos/<owner>/<repo>/activity?ref=<branch>`.
{
  pkgs ? import (import ../.tack).nixpkgs { },
  old,
  cutoff,
  activity ? null,
}:
let
  inherit (pkgs) lib;

  json = file: builtins.fromJSON (builtins.readFile file);
  pins = builtins.fromTOML (builtins.readFile ../.tack/pins.toml);
  new = removeAttrs (json ../.tack/pins.lock.json) [ "$declared" ];
  before = json old;

  commit = locked: locked.rev or locked;
  updated = builtins.attrNames (
    lib.filterAttrs (name: locked: commit locked != commit (before.${name} or null)) new
  );

  refuse = name: reason: throw "tack-cooldown: cannot hold back ${name}: ${reason}";

  source =
    name:
    let
      pin = pins.inputs.${name} or { };
      parsed = builtins.parseFlakeRef (pin.url or (refuse name "it has no url in [inputs.${name}]"));
      branch = {
        type = "github";
        inherit (parsed) owner repo;
        ref = parsed.ref or "HEAD";
      };
    in
    if parsed.type == "github" && { ref = "HEAD"; } // parsed == branch && !(pin ? tag) then
      branch
    else
      refuse name "it does not follow a branch on GitHub";

  # The newest push that is old enough. GitHub lists pushes newest first, and
  # ISO 8601 timestamps compare as strings. A pin that was already newer than
  # the cutoff is kept, so nothing is downgraded, and an input with no push
  # that old keeps its pin.
  select =
    name:
    let
      previous = before.${name}.rev or null;
      pushes = lib.partition (push: push.timestamp <= cutoff) (
        lib.concatLists (json "${activity}/${name}.json")
      );
    in
    if
      previous != null && (pushes.right == [ ] || lib.any (push: push.after == previous) pushes.wrong)
    then
      previous
    else if pushes.right != [ ] then
      (builtins.head pushes.right).after
    else
      refuse name "it has no push that is old enough";

  tooNew = builtins.filter (name: commit new.${name} != select name) updated;
in
{
  # `<input> <owner>/<repo> <ref>` per updated input.
  updated = lib.concatMapStrings (
    name:
    let
      branch = source name;
    in
    "${name} ${branch.owner}/${branch.repo} ${branch.ref}\n"
  ) updated;

  # pins.toml with every updated input frozen at the selected commit, where
  # `tack update` then locks it, and the others where they are.
  config = (pkgs.formats.toml { }).generate "pins.toml" (
    pins
    // {
      inputs = lib.mapAttrs (
        name: pin: pin // { frozen = if lib.elem name updated then select name else true; }
      ) pins.inputs;
    }
  );

  verified =
    tooNew == [ ]
    || throw "tack-cooldown: the lock moves these inputs to other commits than the cooldown allows: ${toString tooNew}";
}
