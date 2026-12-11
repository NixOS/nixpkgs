{
  lib,
  fetchFromGitHub,
  buildGoModule,
  stdenvNoCC,
  writableTmpDirAsHomeHook,
  buf,
  protoc-gen-go,
  protoc-gen-go-grpc,
  grpc-gateway,
  buildNpmPackage,
  installShellFiles,
  versionCheckHook,
  nixosTests,
}:

buildGoModule (finalAttrs: {
  pname = "olivetin";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "3000.24.0";
=======
<<<<<<< HEAD
  version = "3000.24.0";
=======
  version = "3000.24.1";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "3000.24.1";
=======
  version = "3000.24.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "OliveTin";
    repo = "OliveTin";
    tag = finalAttrs.version;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-bJoYVlHC4b78XDOkuX5DSV1UboeNZwPV0hQ4OQRkt2k=";
=======
<<<<<<< HEAD
    hash = "sha256-bJoYVlHC4b78XDOkuX5DSV1UboeNZwPV0hQ4OQRkt2k=";
=======
    hash = "sha256-kK+PuDE15QcdZyokJPTNHhD3w9b90ML7JYu73xnuEB4=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-kK+PuDE15QcdZyokJPTNHhD3w9b90ML7JYu73xnuEB4=";
=======
    hash = "sha256-bJoYVlHC4b78XDOkuX5DSV1UboeNZwPV0hQ4OQRkt2k=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  modRoot = "service";

<<<<<<< HEAD
<<<<<<< HEAD
  vendorHash = "sha256-1M2n3pQpSH9lw93iTOMN5vh0aVZgXn34QLHzAaQE/Wk=";
=======
<<<<<<< HEAD
  vendorHash = "sha256-1M2n3pQpSH9lw93iTOMN5vh0aVZgXn34QLHzAaQE/Wk=";
=======
  vendorHash = "sha256-qAMjz8vXR512/NAIKYRAhCQbnF+Mnq9fW/mSvyyk0oo=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  vendorHash = "sha256-qAMjz8vXR512/NAIKYRAhCQbnF+Mnq9fW/mSvyyk0oo=";
=======
  vendorHash = "sha256-1M2n3pQpSH9lw93iTOMN5vh0aVZgXn34QLHzAaQE/Wk=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  subPackages = [ "." ];

  ldflags = [
    "-s"
    "-w"
    "-X main.version=${finalAttrs.version}"
  ];

  __darwinAllowLocalNetworking = true;

  gen = stdenvNoCC.mkDerivation {
    pname = "olivetin-gen";
    inherit (finalAttrs) version src;

    nativeBuildInputs = [
      writableTmpDirAsHomeHook
      buf
      protoc-gen-go
      protoc-gen-go-grpc
      grpc-gateway
    ];

    buildPhase = ''
      runHook preBuild

      pushd proto
      buf generate
      popd

      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall

      cp -r service/gen $out

      runHook postInstall
    '';

    postFixup = ''
      find $out -type f -name '*.go' -exec \
        sed -i -E 's|//.*protoc-gen-go(-grpc)? +v.*$||' {} +
    '';

    outputHashMode = "recursive";
    outputHash = "sha256-0RVDVeQeiZG3D34VQCir8mfSYqVEqxjlJP8eHM4OCbs=";
  };

  webui = buildNpmPackage {
    pname = "olivetin-webui";
    inherit (finalAttrs) version src;

<<<<<<< HEAD
<<<<<<< HEAD
    npmDepsHash = "sha256-cQv6XPJDzcLhvWpvFi8JUwrprenRX1hpQ2FMVzRu4GI=";
=======
<<<<<<< HEAD
    npmDepsHash = "sha256-cQv6XPJDzcLhvWpvFi8JUwrprenRX1hpQ2FMVzRu4GI=";
=======
    npmDepsHash = "sha256-E0vtAmbdZmkPDOf6dExLHDmy57IMBjOh0mxq1kwubfg=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    npmDepsHash = "sha256-E0vtAmbdZmkPDOf6dExLHDmy57IMBjOh0mxq1kwubfg=";
=======
    npmDepsHash = "sha256-cQv6XPJDzcLhvWpvFi8JUwrprenRX1hpQ2FMVzRu4GI=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

    sourceRoot = "${finalAttrs.src.name}/frontend";

    buildPhase = ''
      runHook preBuild

      make build

      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall

      cp -r dist $out

      runHook postInstall
    '';
  };

  nativeBuildInputs = [ installShellFiles ];

  preBuild = ''
    ln -s ${finalAttrs.gen} gen
    substituteInPlace internal/config/config.go \
      --replace-fail 'config.WebUIDir = "./webui"' 'config.WebUIDir = "${finalAttrs.webui}"'
  '';

  postInstall = ''
    installManPage ../var/manpage/OliveTin.1.gz
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "-version";
  doInstallCheck = true;

  passthru = {
    tests = { inherit (nixosTests) olivetin; };
    releaseSeries = "3k";
    updateScript = ./update.sh;
  };

  meta = {
    description = "Gives safe and simple access to predefined shell commands from a web interface";
    homepage = "https://www.olivetin.app/";
    downloadPage = "https://github.com/OliveTin/OliveTin";
    changelog = "https://github.com/OliveTin/OliveTin/releases/tag/${finalAttrs.version}";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [ defelo ];
    mainProgram = "OliveTin";
  };
})
