{
  lib,
  stdenv,
  buildGoModule,
  buildPackages,
  versionCheckHook,
  fetchFromGitHub,
  installShellFiles,
}:

let
  # Disabled because tests rely on network requests
  disabledTests = [
    "TestTranscript"
    "TestSimpleTest"
    "TestGetPlaylist"
    "TestGetBigPlaylist"
    "TestDownload_SensitiveContent"
    "TestGetVideo_MultiLanguage"
    "TestParseVideo"
    "TestParse_PublishDate"
    "TestDownload_WhenPlayabilityStatusIsNotOK"
    "TestDownload_Regular"
    "TestYoutube_GetItagInfo"
    "TestClient_httpGetBodyBytes"
    "TestClient_httpGetBodyBytes"
    "TestGetStream"
    "TestGetVideoWithManifestURL"
    "TestWebClientGetVideoWithoutManifestURL"
    "TestGetVideoWithoutManifestURL"
    "TestClient_httpGetBodyBytes"
    "TestDownload_FirstStream"
    "TestDownload_AgeRestrictionKeepsClient"
  ];
in
buildGoModule (finalAttrs: {
  pname = "youtubedr";
  version = "2.10.8";

  src = fetchFromGitHub {
    owner = "kkdai";
    repo = "youtube";
    tag = "v${finalAttrs.version}";
    hash = "sha256-CPB+rNpqYoaopgAOhMsS8jVgPgEa1KnHFequnQcNjts=";
  };

  __structuredAttrs = true;

  vendorHash = "sha256-9KJ1lVYDXxIZEbIrH8Sg6A0RT1i4yHwoCaQB30ZNle8=";

  nativeBuildInputs = [
    installShellFiles
  ];

  ldflags = [
    "-s"
    "-X main.version=${finalAttrs.version}"
  ];

  checkFlags = [
    "-skip=${lib.concatStringsSep "|" disabledTests}"
  ];

  postInstall = lib.optionalString (stdenv.hostPlatform.emulatorAvailable buildPackages) (
    let
      emulator = stdenv.hostPlatform.emulator buildPackages;
    in
    ''
      installShellCompletion --cmd ${finalAttrs.meta.mainProgram} \
        --bash <(${emulator} $out/bin/${finalAttrs.meta.mainProgram} completion bash) \
        --fish <(${emulator} $out/bin/${finalAttrs.meta.mainProgram} completion fish) \
        --zsh <(${emulator} $out/bin/${finalAttrs.meta.mainProgram} completion zsh)
    ''
  );

  nativeInstallCheckInputs = [
    versionCheckHook
  ];

  versionCheckProgramArg = "version";
  versionCheckKeepEnvironment = [ "HOME" ];
  doInstallCheck = true;

  meta = {
    homepage = "https://github.com/kkdai/youtube";
    description = "YouTube video download CLI";
    mainProgram = "youtubedr";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.ligerothetiger ];
  };
})
