{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  cacert,
  pkg-config,
  cmake,
  makeWrapper,
  icnsify,
  nix-update-script,
  rcodesign,
  openssl,
  sqlcipher,
  alsa-lib,
  pipewire,
  libGL,
  libx11,
  libxkbcommon,
  wayland,
  libxcursor,
  libxi,
  libxrandr,
  dbus,
  liberation_ttf,
  apple-sdk_15,
}:

let
  runtimeLibraries = [
    libxkbcommon
    wayland
    libGL
    libx11
    libxcursor
    libxi
    libxrandr
    dbus
  ];
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "zapfast";
  version = "0.23.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "crmne";
    repo = "zapfast";
    tag = "v${finalAttrs.version}";
    hash = "sha256-oUB3L4yrrJ993sN0a3VMqZ0oYh3xzbSAb6cisDtLH00=";
  };

  cargoHash = "sha256-gHyB9t8kIpOZhspygapiU6zXVmTkeXEEpaZHrc2EFCg=";

  nativeBuildInputs = [
    pkg-config
    cmake
    rustPlatform.bindgenHook
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ makeWrapper ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    rcodesign
    icnsify
  ];

  buildInputs = [
    openssl
    sqlcipher
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    alsa-lib
    pipewire
    libGL
    libx11
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [ apple-sdk_15 ];

  env.ZAPFAST_TEST_RTL_FONT = "${liberation_ttf}/share/fonts/truetype/LiberationSans-Regular.ttf";

  nativeCheckInputs = [ cacert ];

  cargoTestFlags = lib.optionals stdenv.hostPlatform.isDarwin [
    "--lib"
    "--bin"
    "zapfast"
    # skips "--test" "macos_menu", AppKit menus test fails in build sandbox
  ];

  checkFlags = lib.optionals stdenv.hostPlatform.isDarwin [
    # The sandbox prevents spawning /usr/bin/xattr.
    "--skip=downloaded::tests::a_marked_picture_carries_the_mark_and_still_opens"
  ];

  postFixup =
    lib.optionalString stdenv.hostPlatform.isLinux ''
      wrapProgram $out/bin/zapfast \
        --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath runtimeLibraries}
    ''
    + lib.optionalString stdenv.hostPlatform.isDarwin ''
      rcodesign sign "$out/Applications/ZapFast.app"
    '';

  postInstall =
    lib.optionalString stdenv.hostPlatform.isLinux ''
      install -Dm644 packaging/applications/zapfast.desktop \
        $out/share/applications/zapfast.desktop

      install -Dm644 packaging/icons/zapfast.svg \
        $out/share/icons/hicolor/scalable/apps/zapfast.svg

      install -Dm644 packaging/flatpak/rocks.zapfast.ZapFast.metainfo.xml \
        $out/share/metainfo/rocks.zapfast.ZapFast.metainfo.xml
    ''
    + lib.optionalString stdenv.hostPlatform.isDarwin ''
      app="$out/Applications/ZapFast.app/Contents"
      mkdir -p "$app/MacOS" "$app/Resources"
      cp "$out/bin/zapfast" "$app/MacOS/zapfast"
      icnsify packaging/macos/icon-1024.png -o "$app/Resources/zapfast.icns"
      substitute packaging/macos/Info.plist "$app/Info.plist" \
        --replace-fail __VERSION__ "${finalAttrs.version}"
    '';

  passthru.updateScript = nix-update-script { };

  __darwinAllowLocalNetworking = true;

  meta = {
    description = "Fast native WhatsApp client";
    homepage = "https://zapfast.rocks";
    changelog = "https://github.com/crmne/zapfast/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ iedame ];
    mainProgram = "zapfast";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
