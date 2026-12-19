{
  buildGo127Module,
  fetchFromGitHub,
  fetchNpmDeps,
  lib,
  nodejs_24,
  npmHooks,
  pkg-config,
  stdenv,
  taglib,
  zlib,
  nixosTests,
  nix-update-script,
  versionCheckHook,
  navidrome,
  pkgsCross,
}:

buildGo127Module (finalAttrs: {
  pname = "navidrome";
  version = "0.65.0";

  src = fetchFromGitHub {
    owner = "navidrome";
    repo = "navidrome";
    rev = "9f47a1c";
    hash = "sha256-rY9lm3u4WUUxR3LgC6qvgCozoRt3fM9bGEjuXzKmRsQ=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  vendorHash = "sha256-ZaZNfHKehexVXU/Auosi4a/zpOeUG0Fawt6mBXsuO1c=";

  npmRoot = "ui";

  npmDeps = fetchNpmDeps {
    inherit (finalAttrs) src;
    sourceRoot = "${finalAttrs.src.name}/ui";
    hash = "sha256-gCyJmYRCUv7jc4ku1IhBbaUnX80Oyy9NQEtxRQI6nO0=";
  };

  nativeBuildInputs = [
    nodejs_24
    npmHooks.npmConfigHook
    pkg-config
  ];

  overrideModAttrs = oldAttrs: {
    nativeBuildInputs = lib.filter (drv: drv != npmHooks.npmConfigHook) oldAttrs.nativeBuildInputs;
    preBuild = null;
  };

  buildInputs = [
    taglib
    zlib
  ];

  excludedPackages = [
    "plugins"
    "tools/ctxvariant"
    "tools/sqltext"
  ];

  ldflags = [
    "-X"
    "github.com/navidrome/navidrome/consts.gitSha=${finalAttrs.src.rev}"
    "-X"
    "github.com/navidrome/navidrome/consts.gitTag=v${finalAttrs.version}"
  ];

  env = lib.optionalAttrs stdenv.cc.isGNU {
    CGO_CFLAGS = toString [ "-Wno-return-local-addr" ];
  };

  postPatch = ''
    patchShebangs ui/bin/update-workbox.sh
  '';

  preBuild = ''
    make buildjs
  '';

  tags = [
    "netgo"
    "sqlite_fts5"
  ];

  # Required for navidrome without any plugins to launch
  postInstall = ''
    mkdir -p "$out/share/plugins"
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru = {
    withPlugins =
      f:
      navidrome.override {
        navidrome-unwrapped = finalAttrs.finalPackage;
        wasmPlugins = f pkgsCross.wasi32.navidromePlugins;
      };
    tests.navidrome = nixosTests.navidrome;
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Music Server and Streamer compatible with Subsonic/Airsonic";
    mainProgram = "navidrome";
    homepage = "https://www.navidrome.org/";
    license = lib.licenses.gpl3Only;
    sourceProvenance = with lib.sourceTypes; [ fromSource ];
    maintainers = with lib.maintainers; [
      aciceri
      tebriel
      RossSmyth
    ];
    # Broken on Darwin: sandbox-exec: pattern serialization length exceeds maximum (NixOS/nix#4119)
    broken = stdenv.hostPlatform.isDarwin;
    identifiers.cpeParts = lib.meta.cpeFullVersionWithVendor "navidrome" finalAttrs.version;
  };
})
