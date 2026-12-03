{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "tinylid";
  version = "0-unstable-2026-11-23";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "dkaraush";
    repo = "tinylid";
    rev = "dc720ee2289ff0cbf5959a888294be1b928ac072";
    hash = "sha256-TkcjSxOD2fCSXPLwhI7aHKNgEakmUAm6DGlMpLxSuRQ=";
  };

  cargoHash = "sha256-Uu6hC8oA/a5XL8Vwkbe3irgTAtjz9EVKoO84k+1PpDE=";

  postPatch = ''
    substituteInPlace ./Cargo.toml \
      --replace-fail 'crate-type = ["rlib"]' \
                     'crate-type = ["cdylib"]'
  '';

  postInstall = ''
    install -Dm644 include/tinylid.h -t "$out/include/tinylid"
  '';

  buildFeatures = [ "c-api" ];

  meta = {
    description = "Tiny Language Identification from audio speech for 58 languages";
    homepage = "https://github.com/dkaraush/tinylid";
    # FIXME: wait for https://github.com/dkaraush/tinylid/issues/2
    # marking gpl3Plus tentatively as tinyasr is gpl3Plus
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ nickcao ];
  };
})
