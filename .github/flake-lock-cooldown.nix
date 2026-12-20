# Holds back flake input commits younger than the cooldown in the flake-update
# workflow (#771). Neither `nix flake update` nor Renovate can wait for a
# minimum age on `flake.lock`, so each updated `github` input that is too new
# is locked back to the newest commit of its branch that is old enough.
#
# `old` is the lock before `nix flake update`, `cutoff` a Unix timestamp, and
# `commits` a directory with one `<input>.json` per held input, holding the
# output of `gh api repos/<owner>/<repo>/commits?sha=<ref>&until=<cutoff>`.
{
  old,
  cutoff,
  commits ? null,
}:
let
  lock = file: builtins.fromJSON (builtins.readFile file);
  new = lock ../flake.lock;
  before = lock old;

  # Direct inputs only: transitive ones come from each input's own lock, so
  # they move only when that input does. A `follows` is a list, not a node.
  direct =
    nodes:
    builtins.mapAttrs (_: node: nodes.${node}) (
      builtins.removeAttrs nodes.root.inputs (
        builtins.filter (name: builtins.isList nodes.root.inputs.${name}) (
          builtins.attrNames nodes.root.inputs
        )
      )
    );
  newInputs = direct new.nodes;
  oldInputs = direct before.nodes;

  held = builtins.filter (
    name:
    let
      node = newInputs.${name};
    in
    node.original.type == "github" && !(node.original ? dir) && node.locked.lastModified > cutoff
  ) (builtins.attrNames newInputs);

  lines = f: builtins.concatStringsSep "" (map f held);

  # The newest commit that is old enough. A pin that was already newer than
  # the cutoff is kept, so nothing is downgraded, and an input with no commit
  # that old keeps its pin.
  select =
    name:
    let
      previous = oldInputs.${name} or null;
      candidates = lock "${commits}/${name}.json";
    in
    if previous != null && previous.locked.lastModified > cutoff then
      previous.locked.rev
    else if candidates != [ ] then
      (builtins.head candidates).sha
    else if previous != null then
      previous.locked.rev
    else
      newInputs.${name}.locked.rev;
in
{
  # `<input> <owner>/<repo> <ref>` per held input; `-` when it follows the
  # default branch.
  held = lines (
    name:
    let
      original = newInputs.${name}.original;
    in
    "${name} ${original.owner}/${original.repo} ${original.ref or "-"}\n"
  );

  # `nix flake lock` arguments that lock every held input back.
  overrides = lines (
    name:
    let
      original = newInputs.${name}.original;
    in
    "--override-input ${name} github:${original.owner}/${original.repo}/${select name}\n"
  );
}
