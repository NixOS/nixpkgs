{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  versionCheckHook,
}:
let
  platform =
    {
      aarch64-darwin = "darwin-arm64";
      x86_64-darwin = "darwin-amd64";
      aarch64-linux = "linux-arm64";
      x86_64-linux = "linux-amd64";
    }
    .${stdenv.hostPlatform.system}
      or (throw "boatfactory: unsupported system ${stdenv.hostPlatform.system}");

  hash =
    {
      aarch64-darwin = "sha256-yTXb/pdpgsH92JQ4/D4emv8jC9bT46F76HzkTySwozc=";
      x86_64-darwin = "sha256-UBLt9mEgyNW8tp2EdPlY95s2Ytw5I9k7c3SvYsZdimw=";
      aarch64-linux = "sha256-ce4Dllr/nj9AK7JfePVxDqrjMzeIFZeBxZq6CNkMD2k=";
      x86_64-linux = "sha256-0ou4h8GtDa8hMg7Q9BMcog6l5vceKBqewXwsw2Fxq/k=";
    }
    .${stdenv.hostPlatform.system}
      or (throw "boatfactory: unsupported system ${stdenv.hostPlatform.system}");
in
stdenv.mkDerivation (finalAttrs: {
  pname = "boatfactory";
  version = "12.4.0";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchurl {
    url = "https://github.com/zozo123/boat-factory/releases/download/v${finalAttrs.version}/boatfactory-${platform}";
    inherit hash;
  };

  nativeBuildInputs = lib.optionals stdenv.hostPlatform.isLinux [ autoPatchelfHook ];

  dontUnpack = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 $src $out/bin/boatfactory
    runHook postInstall
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  meta = {
    description = "CLI that runs coding tasks in disposable Boat sandboxes";
    homepage = "https://github.com/zozo123/boat-factory";
    changelog = "https://github.com/zozo123/boat-factory/blob/main/CHANGELOG.md";
    license = lib.licenses.mit;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    maintainers = with lib.maintainers; [ zozo123 ];
    mainProgram = "boatfactory";
    platforms = [
      "aarch64-darwin"
      "x86_64-darwin"
      "aarch64-linux"
      "x86_64-linux"
    ];
  };
})
