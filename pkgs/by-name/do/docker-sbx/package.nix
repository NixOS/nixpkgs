{
  lib,
  fetchurl,
  stdenvNoCC,
  installShellFiles,
  autoPatchelfHook,
  makeWrapper,
  gccForLibs,
  e2fsprogs,
  lz4,
  xxhash,
  zlib,
  zstd,
  versionCheckHook,
}:
let
  hashes = {
<<<<<<< HEAD
<<<<<<< HEAD
    "x86_64-linux" = "sha256-grpQDg2hwTm87wd/FqMYQOBLGaDinjLeULD8jlX87AQ=";
    "aarch64-linux" = "sha256-rBBflGJWvJzzrjIZYsQD4SCuPRhARo1QTybVIpYc0a4=";
    "aarch64-darwin" = "sha256-NvuCC3Mq7S0cRi4+G4SAxhogV56m7KYs1k1x64sEcvY=";
=======
<<<<<<< HEAD
    "x86_64-linux" = "sha256-grpQDg2hwTm87wd/FqMYQOBLGaDinjLeULD8jlX87AQ=";
    "aarch64-linux" = "sha256-rBBflGJWvJzzrjIZYsQD4SCuPRhARo1QTybVIpYc0a4=";
    "aarch64-darwin" = "sha256-NvuCC3Mq7S0cRi4+G4SAxhogV56m7KYs1k1x64sEcvY=";
=======
    "x86_64-linux" = "sha256-T64uBRevgyuaICyh0m+lkpLuWL4xJVnMmyIl4ptFXtg=";
    "aarch64-linux" = "sha256-pNS9c/VDtOGjGATzxIVpxRMRrr7slOtyCW2Y/Gj/aYU=";
    "aarch64-darwin" = "sha256-oSDLkoT6CLAVG/GyX+bvm63u0+Q/MFHCjjUW55vy+6Q=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    "x86_64-linux" = "sha256-T64uBRevgyuaICyh0m+lkpLuWL4xJVnMmyIl4ptFXtg=";
    "aarch64-linux" = "sha256-pNS9c/VDtOGjGATzxIVpxRMRrr7slOtyCW2Y/Gj/aYU=";
    "aarch64-darwin" = "sha256-oSDLkoT6CLAVG/GyX+bvm63u0+Q/MFHCjjUW55vy+6Q=";
=======
    "x86_64-linux" = "sha256-grpQDg2hwTm87wd/FqMYQOBLGaDinjLeULD8jlX87AQ=";
    "aarch64-linux" = "sha256-rBBflGJWvJzzrjIZYsQD4SCuPRhARo1QTybVIpYc0a4=";
    "aarch64-darwin" = "sha256-NvuCC3Mq7S0cRi4+G4SAxhogV56m7KYs1k1x64sEcvY=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };
  platformName = {
    "x86_64-linux" = "linux-amd64";
    "aarch64-linux" = "linux-arm64";
    "aarch64-darwin" = "darwin";
  };
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "docker-sbx";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.55.0";
=======
<<<<<<< HEAD
  version = "0.55.0";
=======
  version = "0.56.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.56.0";
=======
  version = "0.55.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  src =
    let
      throwPlat = throw "Unsupported platform ${stdenvNoCC.hostPlatform.system}";
      p = platformName.${stdenvNoCC.hostPlatform.system} or throwPlat;
    in
    fetchurl {
      url = "https://github.com/docker/sbx-releases/releases/download/v${finalAttrs.version}/DockerSandboxes-${p}.tar.gz";
      hash = hashes.${stdenvNoCC.hostPlatform.system} or throwPlat;
    };

  strictDeps = true;
  __structuredAttrs = true;

  sourceRoot = if stdenvNoCC.hostPlatform.isDarwin then "." else null;

  nativeBuildInputs = [
    installShellFiles
    versionCheckHook
  ]
  ++ lib.optionals stdenvNoCC.hostPlatform.isLinux [
    autoPatchelfHook
    makeWrapper
    e2fsprogs
  ];

  buildInputs = lib.optionals stdenvNoCC.hostPlatform.isLinux [
    lz4
    zlib
    zstd
    xxhash
    gccForLibs
  ];

  dontBuild = true;
  doInstallCheck = true;
  versionCheckProgramArg = "version";
  versionCheckKeepEnvironment = [ "HOME" ];
  preVersionCheck = ''
    export HOME=$TMPDIR
  '';

  installPhase =
    if stdenvNoCC.hostPlatform.isLinux then
      ''
        runHook preInstall

        PREFIX=$out bash ./install.sh

        wrapProgram $out/bin/sbx \
          --prefix PATH : ${lib.makeBinPath [ e2fsprogs ]}

        ${lib.optionalString (stdenvNoCC.buildPlatform.canExecute stdenvNoCC.hostPlatform) ''
          export HOME=$TMPDIR
          $out/bin/sbx completion bash > sbx.bash
          $out/bin/sbx completion fish > sbx.fish
          $out/bin/sbx completion zsh  > sbx.zsh
          installShellCompletion sbx.{bash,fish,zsh}
        ''}

        runHook postInstall
      ''
    else
      ''
        runHook preInstall

        mkdir -pv $out/Applications $out/bin
        cp -rv Sbx.app $out/Applications
        ln -sv $out/Applications/Sbx.app/Contents/MacOS/{sbx,llmman} $out/bin

        installShellCompletion \
          --bash --name sbx.bash Sbx.app/Contents/Resources/completions/bash/sbx \
          --zsh  --name _sbx     Sbx.app/Contents/Resources/completions/zsh/_sbx \
          --fish --name sbx.fish Sbx.app/Contents/Resources/completions/fish/sbx.fish

        runHook postInstall
      '';

  passthru.updateScript = ./update.sh;

  meta = {
    description = "Safe environments for agents";
    longDescription = ''
      Docker Sandboxes provides sandboxes with controlled access to your
      filesystem, network, and tools. This means your agents can work
      autonomously without putting your machine or data at risk.
    '';
    homepage = "https://docs.docker.com/reference/cli/sbx/";
    changelog = "https://github.com/docker/sbx-releases/releases/tag/v${finalAttrs.version}";
    mainProgram = "sbx";
    platforms = builtins.attrNames hashes;
    license = lib.licenses.unfree;
    maintainers = [
      lib.maintainers.skyesoss
      lib.maintainers.erics118
    ];
  };
})
