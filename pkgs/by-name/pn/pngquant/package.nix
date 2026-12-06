{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  libpng,
  zlib,
  lcms2,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "pngquant";
  version = "3.0.3";

  __structuredAttrs = true;

  outputs = [
    "out"
    "man"
  ];

  src = fetchFromGitHub {
    owner = "kornelski";
    repo = "pngquant";
    tag = finalAttrs.version;
    hash = "sha256-u2zEp9Llo+c/+1QGW4V4r40KQn/ATHCTEsrpy7bRf/I=";
    fetchSubmodules = true;
  };

  # Upstream does not ship a Cargo.lock
  # https://github.com/kornelski/pngquant/issues/347
  cargoLock.lockFile = ./Cargo.lock;

  postPatch = ''
    ln -s ${./Cargo.lock} Cargo.lock
  '';

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [
    libpng
    zlib
    lcms2
  ];

  doCheck = false; # Has no Rust-based tests

  postInstall = ''
    install -Dpm0444 pngquant.1 $man/share/man/man1/pngquant.1
  '';

  passthru.updateScript = nix-update-script { extraArgs = [ "--generate-lockfile" ]; };

  meta = {
    homepage = "https://pngquant.org/";
    description = "Tool to convert 24/32-bit RGBA PNGs to 8-bit palette with alpha channel preserved";
    changelog = "https://github.com/kornelski/pngquant/raw/${finalAttrs.version}/CHANGELOG";
    platforms = lib.platforms.unix;
    license = with lib.licenses; [
      gpl3Plus
      hpnd
      bsd2
    ];
    mainProgram = "pngquant";
    maintainers = [ ];
  };
})
