# Holds back input commits younger than the cooldown in the tack-update
# workflow (#771). `tack update` cannot wait for a minimum age, so each updated
# `github:` input that is too new is locked back to the newest commit of its
# branch that is old enough.
#
# `old` is the lock before `tack update`, `cutoff` a Unix timestamp, and
# `commits` a directory with one `<input>.json` per held input, holding the
# output of `gh api repos/<owner>/<repo>/commits?sha=<ref>&until=<cutoff>`.
{
  pkgs ? import (import ../.tack).nixpkgs { },
  old,
  cutoff,
  commits ? null,
}:
let
  inherit (pkgs) lib;

  json = file: builtins.fromJSON (builtins.readFile file);
  pins = builtins.fromTOML (builtins.readFile ../.tack/pins.toml);
  new = removeAttrs (json ../.tack/pins.lock.json) [ "$declared" ];
  before = json old;

  tooNew = locked: !(locked ? lastModified) || locked.lastModified > cutoff;
  commit = locked: locked.rev or locked;
  held = lib.filterAttrs (
    name: locked: commit locked != commit (before.${name} or null) && tooNew locked
  ) new;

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

  # The newest commit that is old enough. A pin that was already newer than
  # the cutoff is kept, so nothing is downgraded, and an input with no commit
  # that old keeps its pin.
  select =
    name:
    let
      previous = before.${name} or null;
      candidates = json "${commits}/${name}.json";
    in
    if previous != null && (tooNew previous || candidates == [ ]) then
      previous.rev
    else if candidates != [ ] then
      (builtins.head candidates).sha
    else
      refuse name "it has no commit that is old enough";
in
{
  # `<input> <owner>/<repo> <ref>` per held input.
  held = lib.concatMapStrings (
    name:
    let
      branch = source name;
    in
    "${name} ${branch.owner}/${branch.repo} ${branch.ref}\n"
  ) (builtins.attrNames held);

  # pins.toml with every held input frozen at the selected commit, where
  # `tack update` then locks it, and the others where they are.
  config = (pkgs.formats.toml { }).generate "pins.toml" (
    pins
    // {
      inputs = lib.mapAttrs (
        name: pin: pin // { frozen = if held ? ${name} then select name else true; }
      ) pins.inputs;
    }
  );

  verified =
    held == { }
    || throw "tack-cooldown: the lock moves these inputs to commits that are too new: ${toString (builtins.attrNames held)}";
}
