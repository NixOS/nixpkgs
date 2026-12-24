{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  runCommand,
  jq,
  binlore,
}:

buildNpmPackage (finalAttrs: {
  pname = "hred";
  version = "2.0.1";

  src = fetchFromGitHub {
    owner = "danburzo";
    repo = "hred";
    rev = "v${finalAttrs.version}";
    hash = "sha256-klOgJlIeCnOxfqM0DwgggEtue7MQl5Lk03lkfA3Zh4w=";
  };

  npmDepsHash = "sha256-8GuHCmexLyMwjbWirDE7E559cL/JsOaDulTc+XzDisY=";

  dontNpmBuild = true;

  passthru.tests = {
    simple = runCommand "hred-test" { } ''
      set -e -o pipefail
      echo '<i id="foo">bar</i>' | ${finalAttrs.finalPackage}/bin/hred 'i#foo { @id => id, @.textContent => text }' -c | ${jq}/bin/jq -c > $out
      [ "$(cat $out)" = '{"id":"foo","text":"bar"}' ]
    '';
  };

  passthru.binlore.out = binlore.synthesize finalAttrs.finalPackage "execer cannot bin/hred";

  meta = {
    description = "Command-line tool to extract data from HTML";
    mainProgram = "hred";
    license = lib.licenses.mit;
    homepage = "https://github.com/danburzo/hred";
    maintainers = with lib.maintainers; [ tejing ];
  };
})
