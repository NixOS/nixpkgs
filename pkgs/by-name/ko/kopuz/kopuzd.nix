{
  lib,
  stdenv,
  rustPlatform,
  fetchurl,
  callPackage,
  kopuz,
  pkg-config,
  cmake,
  git,
  makeWrapper,
  aws-lc,
  openssl,
  cacert,
  alsa-lib,
  libopus,
  sqlite,
  ffmpeg,
  libcdio,
  libcdio-paranoia,
}:

let
  rustyV8Version = "130.0.7";
  rustyV8Target = stdenv.hostPlatform.rust.rustcTarget;
  rustyV8Hashes = {
    "aarch64-unknown-linux-gnu" = "sha256-vu/ns1q+53FZ98tVCWZmsHYwwRBH1fOnTdBlhjcpkVo=";
    "x86_64-unknown-linux-gnu" = "sha256-pkdsuU6bAkcIHEZUJOt5PXdzK424CEgTLXjLtQ80t10=";
  };
  librustyV8 = fetchurl {
    url = "https://github.com/denoland/rusty_v8/releases/download/v${rustyV8Version}/librusty_v8_release_${rustyV8Target}.a.gz";
    hash = rustyV8Hashes.${rustyV8Target};
  };
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "kopuzd";
  inherit (kopuz) version src;

  __structuredAttrs = true;

  cargoHash = "sha256-mxkxMfpZCMpCSDcAdqgG4ow+psBQhsRaGwAzW/gFWzw=";

  postPatch = ''
    substituteInPlace $cargoDepsCopy/*/sqlx-sqlite-*/src/connection/establish.rs \
      --replace-fail 'flags |= SQLITE_OPEN_MEMORY;' 'flags |= SQLITE_OPEN_MEMORY | libsqlite3_sys::SQLITE_OPEN_URI;'
  '';

  nativeBuildInputs = [
    pkg-config
    cmake
    git
    makeWrapper
  ];

  buildInputs = [
    aws-lc
    openssl
    alsa-lib
    libopus
    sqlite
  ];

  env = {
    RUSTY_V8_ARCHIVE = librustyV8;
    SSL_CERT_FILE = "${cacert}/etc/ssl/certs/ca-bundle.crt";
    KOPUZ_PLUGIN_WASM_DIR = finalAttrs.passthru.plugins;
  };

  cargoBuildFlags = [
    "-p"
    "kopuz-kopuzd"
    "-p"
    "kopuz-ctl"
  ];
  cargoTestFlags = finalAttrs.cargoBuildFlags;

  postInstall = ''
    install -Dm644 packaging/systemd/kopuzd.service $out/share/systemd/user/kopuzd.service
    substituteInPlace $out/share/systemd/user/kopuzd.service \
      --replace-fail "ExecStart=kopuzd" "ExecStart=$out/bin/kopuzd"

    wrapProgram $out/bin/kopuzd \
      --prefix PATH : ${lib.makeBinPath [ ffmpeg ]} \
      --prefix LD_LIBRARY_PATH : ${
        lib.makeLibraryPath [
          libcdio
          libcdio-paranoia
        ]
      }
  '';

  passthru.plugins = callPackage ./plugins.nix { kopuzd = finalAttrs.finalPackage; };

  meta = {
    inherit (kopuz.meta)
      homepage
      license
      maintainers
      platforms
      ;
    description = "Music daemon and command-line client for Kopuz";
    mainProgram = "kopuzd";
  };
})
