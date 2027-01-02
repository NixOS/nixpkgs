{
  stdenv,
  nix-update-script,
  lib,
  nixosTests,
  fetchFromGitHub,
  npm-lockfile-fix,
  buildNpmPackage,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "wiki-js";
  version = "3.13.0";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "requarks";
    repo = "wiki";
    rev = finalAttrs.version;
    hash = "sha256-67E+80cG4elCpgCJHCMhvxC+3De66MCqO2Vj7s625KY=";

    postFetch = ''
      ${lib.getExe npm-lockfile-fix} -r $out/frontend/package-lock.json
    '';
  };

  frontend = buildNpmPackage {
    inherit (finalAttrs) version src;
    pname = "${finalAttrs.pname}-frontend";
    sourceRoot = "${finalAttrs.src.name}/frontend";
    npmDepsHash = "sha256-bu4z5vUEiVp1sosdrQQJ+8LtCdMXTROLWUX7Av7bSSU=";

    dontNpmInstall = true;

    preBuild = ''
      npm pkg set version="$version"
      substituteInPlace vite.config.js \
        --replace-fail "../assets" "${placeholder "out"}/assets"
    '';
  };

  blocks = buildNpmPackage {
    inherit (finalAttrs) version src;
    pname = "${finalAttrs.pname}-blocks";
    sourceRoot = "${finalAttrs.src.name}/blocks";
    npmDepsHash = "sha256-6dWJiY/v/7WrJM8WILtqnLSYHtrG37pvPO+0ng4FskE=";

    dontNpmInstall = true;
    npmBuildFlags = [
      "--"
      "-d"
      "${placeholder "out"}/blocks/compiled"
    ];
  };

  backend = buildNpmPackage {
    inherit (finalAttrs) version src;
    pname = "${finalAttrs.pname}-backend";
    sourceRoot = "${finalAttrs.src.name}/backend";
    npmDepsHash = "sha256-pZuxvv62SeVwwRu7jWxyL+ST8rGffF0vYvexkSMPh7E=";

    dontNpmBuild = true;

    preBuild = ''
      npm pkg set version="$version"
    '';
  };

  installPhase = ''
    runHook preInstall

    mkdir -p $out/blocks
    cp -r ${finalAttrs.frontend}/assets $out/assets
    cp -r ${finalAttrs.blocks}/blocks/compiled $out/blocks/compiled
    cp -r ${finalAttrs.backend}/lib/node_modules/wiki-backend/ $out/backend/
    cp config.sample.yml $out/config.sample.yml

    runHook postInstall
  '';

  passthru = {
    tests = { inherit (nixosTests.wiki-js) v3; };
    updateScript = nix-update-script {
      extraArgs = [
        "--subpackage"
        "frontend"
        "--subpackage"
        "backend"
        "--subpackage"
        "blocks"
      ];
    };
  };

  meta = {
    homepage = "https://js.wiki/";
    description = "Modern and powerful wiki app built on Node.js";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [
      minosimo
      Merded
    ];
  };
})
