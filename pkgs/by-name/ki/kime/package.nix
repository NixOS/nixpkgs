{
  lib,
  stdenv,
  rustPlatform,
  rustc,
  cargo,
  fetchFromGitHub,
  fetchpatch,
  pkg-config,
  meson,
  ninja,
  makeWrapper,
  libGL,
  libx11,
  libxcb,
  libxcursor,
  libxi,
  libxrandr,
  libxkbcommon,
  wayland,
  withWayland ? true,
  withIndicator ? true,
  withXim ? true,
  withGtk3 ? true,
  gtk3,
  withGtk4 ? true,
  gtk4,
  withQt5 ? true,
  qt5,
  withQt6 ? false,
  qt6,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "kime";
  version = "3.2.0";

  src = fetchFromGitHub {
    owner = "Riey";
    repo = "kime";
    tag = "v${finalAttrs.version}";
    hash = "sha256-YQQ27pSyuznqOI5o5oqLQIdUPqnrw8UTmD65KL9su3c=";
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version src;
    hash = "sha256-FP7uHsLVozB6kpwCuNFrYY2j6RQUL6n41hfvlFN5/qI=";
  };

  patches = [
    # Qt5 input context discovery fix from upstream #785, merged after the 3.2.0 release.
    (fetchpatch {
      url = "https://github.com/Riey/kime/commit/8369b5faf78a49f3c1d0d0da0f43b5777fbda17d.patch";
      excludes = [ "docs/CHANGELOG.md" ];
      hash = "sha256-PTomeZnWegDtbyZGVxGHtdK+jp9fB7zp1Du9EdOsHuM=";
    })
  ];

  postPatch = ''
    substituteInPlace res/kime.desktop \
      --replace-fail "/usr/bin/kime-xdg-autostart" "$out/bin/kime-xdg-autostart"
    substituteInPlace res/kime-xdg-autostart \
      --replace-fail "/usr/bin/kime" "$out/bin/kime"
  '';

  dontWrapQtApps = true;

  mesonFlags = [
    # Upstream prepends the install prefix when installing the Cargo library.
    "--libdir=lib"
    (lib.mesonEnable "gtk3" withGtk3)
    (lib.mesonEnable "gtk4" withGtk4)
    (lib.mesonEnable "qt5" withQt5)
    (lib.mesonEnable "qt6" withQt6)
    (lib.mesonEnable "indicator" withIndicator)
    (lib.mesonEnable "xim" withXim)
    (lib.mesonEnable "wayland" withWayland)
    (lib.mesonOption "cargo_profile" "release")
  ]
  ++ lib.optional withQt5 (
    lib.mesonOption "qt5_plugindir" "${placeholder "out"}/${qt5.qtbase.qtPluginPrefix}"
  )
  ++ lib.optional withQt6 (
    lib.mesonOption "qt6_plugindir" "${placeholder "out"}/${qt6.qtbase.qtPluginPrefix}"
  );

  # Qt5 and Qt6 setup hooks cannot be loaded together. Let Meson discover Qt6
  # explicitly when both input modules are enabled.
  preConfigure = lib.optionalString (withQt5 && withQt6) ''
    export PATH="${qt6.qtbase}/bin:$PATH"
    export NIX_LDFLAGS="''${NIX_LDFLAGS:-} -rpath ${lib.getLib qt6.qtbase}/lib"
    export PKG_CONFIG_PATH="${qt6.qtbase}/lib/pkgconfig''${PKG_CONFIG_PATH:+:$PKG_CONFIG_PATH}"
  '';

  doCheck = true;
  checkPhase = ''
    runHook preCheck
    (cd .. && cargo test --release --frozen)
    runHook postCheck
  '';

  postFixup = ''
    # The daemon looks up its modules by name.
    wrapProgram "$out/bin/kime" --prefix PATH : "$out/bin"

    # The candidate window and kime-wayland load their display libraries at runtime.
    wrapProgram "$out/bin/kime-candidate-window" \
      --prefix LD_LIBRARY_PATH : "${
        lib.makeLibraryPath [
          libGL
          libx11
          libxcb
          libxcursor
          libxi
          libxrandr
          libxkbcommon
          wayland
        ]
      }"
  ''
  + lib.optionalString withWayland ''
    wrapProgram "$out/bin/kime-wayland" \
      --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath [ wayland ]}"
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    # Don't pipe output to head directly it will cause broken pipe error https://github.com/rust-lang/rust/issues/46016
    kimeVersion=$(echo "$($out/bin/kime --version)" | head -n1)
    echo "'kime --version | head -n1' returns: $kimeVersion"
    [[ "$kimeVersion" == "kime ${finalAttrs.version}" ]]
    runHook postInstallCheck
  '';

  buildInputs = [
    libxkbcommon
    wayland
  ]
  ++ lib.optionals withGtk3 [ gtk3 ]
  ++ lib.optionals withGtk4 [ gtk4 ]
  ++ lib.optionals withQt5 [ qt5.qtbase ]
  ++ lib.optionals (withQt6 && !withQt5) [ qt6.qtbase ];

  nativeBuildInputs = [
    pkg-config
    meson
    ninja
    makeWrapper
    rustPlatform.bindgenHook
    rustPlatform.cargoSetupHook
    rustc
    cargo
  ];

  env = {
    RUST_BACKTRACE = 1;
  };

  meta = {
    homepage = "https://github.com/Riey/kime";
    description = "Korean IME";
    license = lib.licenses.gpl3Plus;
    maintainers = [ lib.maintainers.riey ];
    platforms = lib.platforms.linux;
  };
})
