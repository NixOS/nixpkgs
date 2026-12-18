{
  lib,
  stdenv,
  nixosTests,
  fetchFromGitHub,
  rustPlatform,
  yarn-berry_4,
  nodejs,
  pdfium,
  openssl,
  dbus,
  glib,
  gtk3,
  webkitgtk_4_1,
  cacert,
  pkg-config,
  makeWrapper,
  sqlite,
  nix-update-script,
  writableTmpDirAsHomeHook,
  zstd,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "stump";
  version = "0.1.16";

  src = fetchFromGitHub {
    owner = "stumpapp";
    repo = "stump";
    tag = "v${finalAttrs.version}";
    hash = "sha256-kZE0Q/AUOQfgOAB0iWw0TLm+wAP3L6IVl+lSTFVa15k=";
  };

  frontend = stdenv.mkDerivation (finalAttrs': {
    pname = "stump-frontend";
    inherit (finalAttrs) src version;

    missingHashes = ./missing-hashes.json;
    yarnOfflineCache = yarn-berry_4.fetchYarnBerryDeps {
      inherit (finalAttrs') src missingHashes;
      hash = "sha256-KlmAbXIRPu0rUbLvE6Zm0ZX9g2UMjnm3SF5g3LaBI4s=";
    };

    nativeBuildInputs = [
      yarn-berry_4
      yarn-berry_4.yarnBerryConfigHook
      nodejs
    ];

    # skip mobile workspace postinstall script
    env.YARN_ENABLE_SCRIPTS = "false";

    buildPhase = ''
      runHook preBuild
      yarn workspace @stump/web build
      runHook postBuild
    '';

    installPhase = ''
      mv ./apps/web/dist $out
    '';
  });

  __structuredAttrs = true;

  cargoHash = "sha256-qOex4LxlBuh8auit7Wx/CuO21HKNULgDeXIuYpZeyJI=";

  cargoBuildFlags = [
    "--package"
    "stump_server"
    "--bin"
    "stump_server"
  ];

  env.GIT_REV = "v${finalAttrs.version}";

  nativeBuildInputs = [
    pkg-config
    makeWrapper
  ];

  nativeCheckInputs = [
    cacert
    writableTmpDirAsHomeHook
  ];

  buildInputs = [
    openssl
    dbus
    glib
    gtk3
    sqlite
    webkitgtk_4_1
    zstd
  ];

  postInstall = ''
    wrapProgram $out/bin/stump_server \
      --set-default STUMP_CONFIG_DIR /var/lib/stump/config \
      --set-default STUMP_CLIENT_DIR ${finalAttrs.frontend} \
      --set-default STUMP_PORT 10001 \
      --set-default STUMP_PROFILE release \
      --set-default PDFIUM_PATH ${pdfium}/lib/libpdfium.so \
      --set-default API_VERSION v1
  '';

  passthru = {
    tests = nixosTests.stump;
    updateScript = nix-update-script {
      extraArgs = [
        "--subpackage"
        "frontend"
      ];
    };
  };

  meta = {
    homepage = "https://stumpapp.dev/";
    description = "A free and open source comics, manga and digital book server with OPDS support";
    license = lib.licenses.mit;
    platforms = lib.platforms.all;
    mainProgram = "stump_server";
    maintainers = with lib.maintainers; [
      jvanbruegge
      stepbrobd
      tr3foil
    ];
  };
})
