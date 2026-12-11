{
  lib,
  stdenvNoCC,
  fetchurl,
  autoPatchelfHook,
  versionCheckHook,
}:

let
  # Upstream publishes prebuilt binaries only; no source is available.
  # x86_64-linux uses the baseline build because the default one requires AVX2 (x86-64-v3).
  platforms = {
    x86_64-linux = {
      target = "linux-x86_64-baseline";
      hash = "sha256-qQsEt1fF4GBmx68c5Xg7eWAQaB8+yBf9LEtC5OK1fVk=";
    };
    aarch64-linux = {
      target = "linux-arm64";
      hash = "sha256-Q6QtZNHYZcMejGjX8oy9fl5oRopHqoIuryuo9cgHmQc=";
    };
    # The upstream binary targets macOS 15.0 or newer (LC_BUILD_VERSION minos).
    aarch64-darwin = {
      target = "macos-arm64";
      hash = "sha256-cD7IN1UU09+XZuVbbR+0gIvi/kpDbyrfoL5vq3diGIA=";
    };
  };
  platform =
    platforms.${stdenvNoCC.hostPlatform.system}
      or (throw "bgrep: unsupported system ${stdenvNoCC.hostPlatform.system}");
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "bgrep";
  version = "0.1.7";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchurl {
    url = "https://blood-lang.org/releases/bgrep/v${finalAttrs.version}/bgrep-${finalAttrs.version}-${platform.target}.tar.gz";
    inherit (platform) hash;
  };

  sourceRoot = ".";

  nativeBuildInputs = lib.optionals stdenvNoCC.hostPlatform.isLinux [ autoPatchelfHook ];

  installPhase = ''
    runHook preInstall

    install -Dm755 bgrep -t $out/bin
    install -Dm644 LICENSE UNICODE-LICENSE.txt -t $out/share/licenses/bgrep

    runHook postInstall
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.updateScript = ./update.sh;

  meta = {
    description = "Recursive line-oriented searcher compatible with ripgrep";
    homepage = "https://blood-lang.org/bgrep";
    changelog = "https://blood-lang.org/changelog#bgrep";
    license = lib.licenses.AND [
      lib.licenses.mit
      lib.licenses.unicode-30
    ];
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    maintainers = with lib.maintainers; [ anntnzrb ];
    platforms = lib.attrNames platforms;
    mainProgram = "bgrep";
  };
})
