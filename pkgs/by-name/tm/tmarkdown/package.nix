{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  fixDarwinDylibNames,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "tmarkdown";
  version = "0-unstable-2026-12-03";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "desktop-app";
    repo = "tmarkdown";
    rev = "dd7cf4866be733acc1e22becc257143f4720c198";
    hash = "sha256-CUKGiB0XCuGtEI50Ebmkr4aIX1GH+FdC8PpeunYGxU4=";
  };

  cargoHash = "sha256-LIsffdHVfhQE+cRHQq/FN8pU7zcnELDgIGAtFGw1dIQ=";

  postPatch = ''
    substituteInPlace ./ffi/Cargo.toml \
      --replace-fail 'crate-type = ["rlib", "staticlib"]' \
                     'crate-type = ["cdylib"]'
  '';

  postInstall = ''
    install -Dm644 include/tmarkdown.h -t "$out/include/tmarkdown"
  '';

  nativeBuildInputs = lib.optionals stdenv.hostPlatform.isDarwin [
    fixDarwinDylibNames
  ];

  cargoBuildFlags = [ "--package=tmarkdown-c" ];

  meta = {
    description = "Markdown parser of cmark-gfm in safe Rust, for Telegram Desktop";
    homepage = "https://github.com/desktop-app/tmarkdown";
    license = lib.licenses.AND [
      lib.licenses.mit
      lib.licenses.bsd2
    ];
    maintainers = with lib.maintainers; [ nickcao ];
  };
})
