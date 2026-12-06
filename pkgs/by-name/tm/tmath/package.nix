{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "tmath";
  version = "0-unstable-2026-12-03";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "desktop-app";
    repo = "tmath";
    rev = "07d318749f99f6fb876d94191fb816595eb32eb3";
    hash = "sha256-Ce1x3Xhawp0h5wSi3GDwrxDMD7jMCIXygvD5XwFSOKs=";
  };

  cargoHash = "sha256-8+DWTIpvEOOSc84Bue2Mk2uG1uQYaJGethGobQoeDLY=";

  postPatch = ''
    substituteInPlace ./ffi/Cargo.toml \
      --replace-fail 'crate-type = ["rlib", "staticlib"]' \
                     'crate-type = ["cdylib"]'
  '';

  postInstall = ''
    install -Dm644 include/tmath.h -t "$out/include/tmath"
    cp -R ./replay/.                  "$out/include/tmath"
  '';

  cargoBuildFlags = [ "--package=tmath-c" ];

  meta = {
    description = "LaTeX math layout for Telegram Desktop in safe Rust";
    homepage = "https://github.com/desktop-app/tmath";
    license = lib.licenses.AND [
      lib.licenses.mit
      lib.licenses.knuth
      lib.licenses.ofl
      (lib.licenses.mkLicense {
        shortName = "doublestroke";
        fullName = "DoubleStroke Font License";
        url = "https://ctan.net/fonts/doublestroke/dsdoc.pdf#page=1";
      })
    ];
    maintainers = with lib.maintainers; [ nickcao ];
  };
})
