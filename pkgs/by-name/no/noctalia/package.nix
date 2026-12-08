{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchpatch2,
  nix-update-script,

  # build
  meson,
  ninja,
  pkg-config,
  wayland-scanner,
  makeBinaryWrapper,
  autoAddDriverRunpath,
  installShellFiles,
  versionCheckHook,

  # libraries
  cairo,
  curl,
  fontconfig,
  freetype,
  glib,
  harfbuzz,
  jemalloc,
  libGL,
  libheif,
  libical,
  libjxl,
  libqalculate,
  librsvg,
  libsecret,
  libsndfile,
  libsodium,
  libwebp,
  libxkbcommon,
  libxml2,
  md4c,
  nlohmann_json,
  pam,
  pango,
  pipewire,
  polkit,
  sdbus-cpp_2,
  stb,
  systemdLibs,
  tomlplusplus,
  tzdata,
  wayland,
  wayland-protocols,
  wireplumber,

  # runtime
  gitMinimal,
  gsettings-desktop-schemas,
}:

stdenv.mkDerivation (finalAttrs: {
  __structuredAttrs = true;

  pname = "noctalia";
  version = "5.7.0";

  src = fetchFromGitHub {
    owner = "noctalia-dev";
    repo = "noctalia";
    tag = "v${finalAttrs.version}";
    hash = "sha256-cYii5OGvs1KscSM72T1zr0BuTxSM6OyaRiGtIzCTwxs=";
  };

  patches = [
    # See https://github.com/noctalia-dev/noctalia/pull/5507
    (fetchpatch2 {
      name = "noctalia-tomlplusplus-3.5.0-compat.patch";
      url = "https://github.com/noctalia-dev/noctalia/commit/3f790cf06ebc93284e571f43100e07cef3c8af0f.diff?full_index=1";
      hash = "sha256-9kbqfImN5//uZGLCSQbyqxzBmUV2i1wKDdCl6EERFms=";
    })
  ];

  strictDeps = true;

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
    wayland-scanner
    makeBinaryWrapper
    autoAddDriverRunpath
    installShellFiles
  ];

  buildInputs = [
    cairo
    curl
    fontconfig
    freetype
    glib
    harfbuzz
    jemalloc
    libGL
    libheif
    libical
    libjxl
    libqalculate
    librsvg
    libsecret
    libsndfile
    libsodium
    libwebp
    libxkbcommon
    libxml2
    md4c
    nlohmann_json
    pam
    pango
    pipewire
    polkit
    sdbus-cpp_2
    stb
    systemdLibs
    tomlplusplus
    wayland
    wayland-protocols
    wireplumber
  ];

  mesonFlags = [
    (lib.mesonEnable "tests" true)
    (lib.mesonEnable "jemalloc" (!stdenv.hostPlatform.isMusl))
  ];

  mesonBuildType = "release";

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd noctalia \
      --bash <($out/bin/noctalia completions bash) \
      --fish <($out/bin/noctalia completions fish) \
      --zsh <($out/bin/noctalia completions zsh)
  '';

  # plugins are installed by cloning their repos; the icon theme is read and
  # color-scheme written through the org.gnome.desktop.interface GSettings schema
  postFixup = ''
    wrapProgram $out/bin/noctalia \
      --suffix PATH : ${lib.makeBinPath [ gitMinimal ]} \
      --suffix XDG_DATA_DIRS : ${glib.getSchemaDataDirPath gsettings-desktop-schemas}
  '';

  doCheck = stdenv.buildPlatform.canExecute stdenv.hostPlatform;
  # Broken in 5.7.0
  disabledTests = [ "noctalia:plugin_file_cache" ];

  nativeCheckInputs = [
    tzdata
    gitMinimal
  ];

  doInstallCheck = stdenv.buildPlatform.canExecute stdenv.hostPlatform;

  nativeInstallCheckInputs = [
    versionCheckHook
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Sleek, customizable desktop shell crafted for Wayland";
    homepage = "https://noctalia.dev";
    changelog = "https://noctalia.dev/changelogs#v${finalAttrs.version}";
    license = with lib.licenses; [
      mit
      asl20 # material_color_utilities is Apache 2.0
    ];
    mainProgram = "noctalia";
    maintainers = with lib.maintainers; [
      samiser
      pyrox0
    ];
    platforms = lib.platforms.linux;
  };
})
