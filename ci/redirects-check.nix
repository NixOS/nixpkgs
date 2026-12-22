{
  lib,
  jq,
  runCommand,
  writeText,
  redirectsFile,
}:
{
  base,
  head,
}:
let
  help = writeText "redirects-check-help" ''
    Please don't remove old URLs, since this will break links and bookmarks.
    Redirect them to a different anchor, such as a release note mentioning the removal.

    To avoid manual book keeping, inside `nix-shell ${dirOf redirectsFile}` run:
      redirects remove-and-redirect <old-id> <target-id>
  '';

  redirects =
    root:
    lib.fileset.toSource {
      inherit root;
      fileset = lib.path.append root redirectsFile;
    };
in
runCommand "redirects-check" { nativeBuildInputs = [ jq ]; } ''
  removed=$(comm -23 \
    <(jq -r '.[][]' "${redirects base}/${redirectsFile}" | sort -u) \
    <(jq -r '.[][]' "${redirects head}/${redirectsFile}" | sort -u))
  if [ -n "$removed" ]; then
    cat ${help}
    echo
    echo "URLs removed from ${redirectsFile}:"
    while IFS= read -r url; do echo "  $url"; done <<< "$removed"
    exit 1
  fi
  touch $out
''
