{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  git,
  lld,
  ninja,
  pkg-config,
  makeBinaryWrapper,
  capstone,
  curl,
  fontconfig,
  gamemode,
  glib,
  glib-networking,
  gtk4,
  hicolor-icon-theme,
  libadwaita,
  elfutils,
  ffmpeg,
  libglvnd,
  libplacebo,
  libpng,
  libsecret,
  libsoup_3,
  utf8proc,
  libyaml,
  minizip,
  nlohmann_json,
  openssl,
  sdl3,
  sdl3-ttf,
  webkitgtk_6_0,
  zlib,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "nightcap";
  version = "0.5.5";

  src = fetchFromGitHub {
    owner = "CoderDayton";
    repo = "${finalAttrs.pname}";
    tag = "v${finalAttrs.version}";
    fetchSubmodules = true;
    hash = "sha256-fYzyHWjyKFEWNwosUAw5a8Z/KtvRqIrpsler18az9V8=";
  };

  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs = [
    cmake
    git
    lld
    ninja
    pkg-config
    makeBinaryWrapper
  ];

  buildInputs = [
    capstone
    curl
    fontconfig
    # Loaded with dlmopen at runtime. Keeping it here also adds libgamemode.so.0
    # to the wrapped binaries.
    gamemode
    glib
    glib-networking
    gtk4
    hicolor-icon-theme
    libadwaita
    elfutils
    ffmpeg
    libglvnd
    libplacebo
    libpng
    libsecret
    libsoup_3
    utf8proc
    libyaml
    minizip
    nlohmann_json
    openssl
    sdl3
    sdl3-ttf
    webkitgtk_6_0
    zlib
  ];

  cmakeFlags = [
    "-DCMAKE_BUILD_TYPE=Release"
    "-DCMAKE_INSTALL_LIBDIR=lib"
    "-DMOCKTAIL_DEFAULT_COMPATIBILITY_MANIFEST=${placeholder "out"}/share/mocktail/metadata/roblox_compatibility.json"
    "-DMOCKTAIL_DEFAULT_SIGNING_TRUST_MANIFEST=${placeholder "out"}/share/mocktail/metadata/roblox_signing_certificates.json"
    "-DMOCKTAIL_DEFAULT_DOWNLOAD_SOURCES_MANIFEST=${placeholder "out"}/share/mocktail/metadata/roblox_download_sources.json"
    "-DBUILD_TESTING=OFF"
  ];

  postInstall = ''
    rm $out/bin/mocktail
    makeWrapper $out/lib/mocktail/mocktail $out/bin/mocktail \
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath finalAttrs.buildInputs} \
      --prefix GIO_EXTRA_MODULES : "${glib-networking}/lib/gio/modules"
  '';

  meta = {
    description = "Android x86-64 Roblox compatibility runtime for Linux";
    homepage = "https://github.com/CoderDayton/nightcap";
    changelog = "https://github.com/CoderDayton/nightcap/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [
      inomish
      coderdayton
    ];
    mainProgram = "mocktail";
  };
})
