{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  nodejs,
  nixosTests,
}:

buildNpmPackage {
  pname = "zotero-translation-server";
  version = "2.0.5-unstable-2026-12-07";

  src = fetchFromGitHub {
    owner = "zotero";
    repo = "translation-server";
    rev = "dc641b4e03bd0ac9060ece42e4b823301475afbd";
    hash = "sha256-Yap+ds5QTJtVXmQEJP3AN+dlaV1lVYB8nZPi+M94k9c=";
    fetchSubmodules = true;
  };

  npmDepsHash = "sha256-a9jrComPgnl/bB54BQls7LExBLE0v+0Ap+6genEVVxk=";

  makeCacheWritable = true;

  dontNpmBuild = true;

  postInstall = ''
    mkdir -p $out/bin/ $out/share/zotero-translation-server/
    makeWrapper ${lib.getExe nodejs} $out/bin/translation-server \
      --add-flags "$out/lib/node_modules/translation-server/src/server.js"
    ln -s $out/lib/node_modules/translation-server/config $out/share/zotero-translation-server/config
    ln -s $out/lib/node_modules/translation-server/modules $out/share/zotero-translation-server/modules
  '';

  passthru.tests = {
    inherit (nixosTests) zotero-translation-server;
  };

  meta = {
    description = "Node.js-based server to run Zotero translators";
    homepage = "https://github.com/zotero/translation-server";
    license = lib.licenses.agpl3Only;
    maintainers = [ ];
    mainProgram = "translation-server";
  };
}
