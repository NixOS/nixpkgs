{
  lib,
  buildPackages,
  stdenv,
  fetchFromGitHub,
  meson,
  ninja,
  pkg-config,
  freetype,
  harfbuzz,
  libgit2,
  libkqueue,
  libuchardet,
  libzip,
  lua5_5,
  luajit,
  mbedtls_4,
  pcre2,
  sdl3,
  sdl3-image,
  sdl3-net,
  xz,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "pragtical";
  version = "3.11.2";
  pluginManagerRev = "v1.5.2";
  linenoiseRev = "e78e236c8d85c078fdd9fc4e1f08716058aa1a42";

  src = fetchFromGitHub {
    owner = "pragtical";
    repo = "pragtical";
    tag = "v${finalAttrs.version}";
    fetchSubmodules = true;

    # also fetch required git submodules
    postFetch = ''
      cd "$out"

      # The CA bundle is platform-independent data. Taking it from
      # buildPackages avoids cross-building cacert for it.
      export NIX_SSL_CERT_FILE=${buildPackages.cacert}/etc/ssl/certs/ca-bundle.crt

      substituteInPlace subprojects/ppm.wrap \
        --replace-fail 'revision = head' 'revision = ${finalAttrs.pluginManagerRev}'
      substituteInPlace subprojects/linenoise.wrap \
        --replace-fail 'revision = master' 'revision = ${finalAttrs.linenoiseRev}'

      ${lib.getExe buildPackages.meson} subprojects download \
        colors linenoise plugins ppm widget

      find subprojects -type d -name .git -prune -execdir rm -r {} +
    '';

    hash = "sha256-OkvtPH8XiF3nkZ66PnKm+++NWWDK1ypGmjiZYGOiIe8=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    lua5_5 # embeds ppm.lua into the ppm binary as a C string at build time
    meson
    ninja
    pkg-config
  ];

  buildInputs = [
    freetype
    harfbuzz
    libgit2
    libkqueue # optional
    libuchardet
    libzip
    lua5_5
    luajit
    mbedtls_4
    pcre2
    sdl3
    sdl3-image
    sdl3-net
    xz
    zlib
  ];

  mesonFlags = [
    (lib.mesonBool "use_system_lua" true)
  ];

  meta = {
    changelog = "https://github.com/pragtical/pragtical/blob/${finalAttrs.src.rev}/changelog.md";
    description = "Practical and pragmatic code editor";
    homepage = "https://pragtical.dev";
    license = lib.licenses.mit;
    mainProgram = "pragtical";
    maintainers = with lib.maintainers; [
      suhr
      tomasajt
    ];
    platforms = lib.platforms.linux;
  };
})
