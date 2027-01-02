{
  lib,
  stdenvNoCC,
  autoPatchelfHook,
  fetchurl,
  installShellFiles,
  zlib,
}:
let
  version = "1.1.3";
  inherit (stdenvNoCC.hostPlatform) system;
  throwSystem = throw "Unsupported system: ${system}.";

  plat =
    {
      aarch64-linux = "linux-arm64-baseline";
      x86_64-linux = "linux-amd64";
      aarch64-darwin = "darwin-arm64";
    }
    .${system} or throwSystem;

  hash =
    {
      aarch64-linux = "sha256-dzrg7WaqU/f8GAcxa48T7jGqDCJk6u7xZrqXCe/8Bsk=";
      x86_64-linux = "sha256-J+XpYjXgQ5Pu9fUJzzYmDyxUoWseIUvRoTGOQU068sQ=";
      aarch64-darwin = "sha256-kbdhmL6szOI1mfOA3/TWUZJPeM8m/ajo/TWPlHmhS3w=";
    }
    .${system} or throwSystem;
in
stdenvNoCC.mkDerivation {
  pname = "floci-cli";
  inherit version;

  __structuredAttrs = true;

  src = fetchurl {
    url = "https://github.com/floci-io/floci-cli/releases/download/${version}/floci-${plat}";
    inherit hash;
  };

  nativeBuildInputs =
    if stdenvNoCC.hostPlatform.isLinux then
      [
        installShellFiles
        autoPatchelfHook
      ]
    else
      [
        installShellFiles
      ];

  buildInputs = if stdenvNoCC.hostPlatform.isLinux then [ zlib ] else [ ];

  strictDeps = true;

  dontUnpack = true;
  dontConfigure = true;
  dontBuild = true;
  dontStrip = stdenvNoCC.hostPlatform.isDarwin;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin
    install -m755 $src $out/bin/floci

    runHook postInstall
  '';

  postFixup =
    if stdenvNoCC.buildPlatform.canExecute stdenvNoCC.hostPlatform then
      (if stdenvNoCC.hostPlatform.isLinux then ''autoPatchelf "$out/bin/floci"'' else "")
      + ''

        installShellCompletion --cmd floci \
          --bash <($out/bin/floci completion bash) \
          --zsh <($out/bin/floci completion zsh)
      ''
    else
      "";

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck

    $out/bin/floci version | grep -q "${version}"

    runHook postInstallCheck
  '';

  passthru.updateScript = ./update.sh;

  meta = {
    description = "Official CLI for the Floci local cloud emulators";
    homepage = "https://github.com/floci-io/floci-cli";
    changelog = "https://github.com/floci-io/floci-cli/releases/tag/${version}";
    license = lib.licenses.mit;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    maintainers = with lib.maintainers; [
      _0xf4z
    ];
    mainProgram = "floci";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];
  };
}
