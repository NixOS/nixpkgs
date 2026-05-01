{
  lib,
  buildNpmPackage,
  fetchurl,
  nix-update-script,
}:

buildNpmPackage (finalAttrs: {
  pname = "bird-lsp";
  version = "1.1.0";

  src = fetchurl {
    url = "https://registry.npmjs.org/@birdcc/cli/-/cli-${finalAttrs.version}.tgz";
    hash = "sha256-GNN7HiVuTzY411ZhOCsniz3S5cvjcPWz1mzMXnW4PuA=";
  };

  __structuredAttrs = true;

  postPatch = ''
    ln -s ${./package-lock.json} package-lock.json
  '';

  npmDepsHash = "sha256-HWuNDbFa602RWyl1YV12WkEC2Khuaf2ww1S8uc9tRXk=";
  dontNpmBuild = true;

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--generate-lockfile"
    ];
  };

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    printf 'router id 192.0.2.1;\nprotocol device {}\n' > smoke.conf
    "$out/bin/birdcc" lint smoke.conf
    "$out/bin/birdcc" fmt --engine dprint --write smoke.conf
    runHook postInstallCheck
  '';

  meta = {
    description = "Modern Language Server Protocol support for BIRD2 configuration files";
    homepage = "https://github.com/bird-chinese-community/BIRD-LSP";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ frantathefranta ];
    mainProgram = "birdcc";
  };
})
