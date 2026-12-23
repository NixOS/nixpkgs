{
  buildGoModule,
  callPackage,
  fetchFromGitHub,
  lib,
  versionCheckHook,
}:
buildGoModule (finalAttrs: {
  pname = "lazyspotify";
  version = "0.7.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "dubeyKartikay";
    repo = "lazyspotify";
    tag = "v${finalAttrs.version}";
    hash = "sha256-4sREW7WXcnX8zH5bcqkEypAnfzlgvTsOyKH3ZbKw7Z0=";
  };

  vendorHash = "sha256-Axdt3/3ZOZY9Z5VUI6Wh77oIREOO26ODMyEgtscTmn8=";

  subPackages = [ "cmd/lazyspotify" ];

  ldflags = [
    "-s"
    "-w"
    "-X github.com/dubeyKartikay/lazyspotify/buildinfo.Version=${finalAttrs.version}"
    "-X github.com/dubeyKartikay/lazyspotify/buildinfo.PackagedDaemonPath=${
      lib.getExe (callPackage ./go-librespot.nix { })
    }"
  ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  meta = {
    description = "Terminal Spotify client for macOS and Linux";
    homepage = "https://dubeykartikay.github.io/lazyspotify/";
    changelog = "https://github.com/dubeyKartikay/lazyspotify/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "lazyspotify";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    maintainers = with lib.maintainers; [
      eConnah
    ];
  };
})
