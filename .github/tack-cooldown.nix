# Holds back input commits younger than the cooldown in the tack-update
# workflow (#771). `tack update` cannot wait for a minimum age, so each updated
# `github:` input that is too new is locked back to the newest commit of its
# branch that is old enough.
#
# `old` is the lock before `tack update`, `cutoff` a Unix timestamp, and
# `commits` a directory with one `<input>.json` per held input, holding the
# output of `gh api repos/<owner>/<repo>/commits?sha=<ref>&until=<cutoff>`.
{
  old,
  cutoff,
  commits ? null,
}:
let
  json = file: builtins.fromJSON (builtins.readFile file);
  inherit (builtins.fromTOML (builtins.readFile ../.tack/pins.toml)) inputs;
  new = json ../.tack/pins.lock.json;
  before = json old;

  # `[ owner repo "/ref" ref ]`, or null for an input that is not on GitHub.
  github = name: builtins.match "github:([^/]+)/([^/]+)(/(.+))?" inputs.${name}.url;

  held = builtins.filter (name: github name != null && new.${name}.lastModified > cutoff) (
    builtins.attrNames inputs
  );

  lines = f: builtins.concatStringsSep "" (map f held);

  # The newest commit that is old enough. A pin that was already newer than
  # the cutoff is kept, so nothing is downgraded, and an input with no commit
  # that old keeps its pin.
  select =
    name:
    let
      previous = before.${name} or null;
      candidates = json "${commits}/${name}.json";
    in
    if previous != null && previous.lastModified > cutoff then
      previous.rev
    else if candidates != [ ] then
      (builtins.head candidates).sha
    else if previous != null then
      previous.rev
    else
      new.${name}.rev;
in
{
  # `<input> <owner>/<repo> <ref>` per held input; `-` when it follows the
  # default branch.
  held = lines (
    name:
    let
      url = github name;
      ref = builtins.elemAt url 3;
    in
    "${name} ${builtins.elemAt url 0}/${builtins.elemAt url 1} ${if ref == null then "-" else ref}\n"
  );

  # A sed script that freezes every held input at the selected commit, where
  # `tack update` then locks it.
  sed = lines (name: ''s|^\[inputs\.${name}]$|&\nfrozen = "${select name}"|'' + "\n");
}
