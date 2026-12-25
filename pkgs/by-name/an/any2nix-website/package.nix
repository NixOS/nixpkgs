{
  bun,
  fetchFromTangled,
  lib,
  nix-update-script,
  nixosTests,
  rustPlatform,
  stdenvNoCC,
  writableTmpDirAsHomeHook,
}:
let
  pname = "any2nix-website";
  version = "0.1.8";
  src = fetchFromTangled {
    did = "did:plc:6apx5fp53feyw3wp45cs3qm3";
    tag = "${pname}-v${version}";
    hash = "sha256-RfRxb1nSWbrLBt1/Pqu4wcqPlNac94J6GhtwWUzqxYg=";
  };
  node_modules = stdenvNoCC.mkDerivation {
    pname = "${pname}-node_modules";
    inherit version;
    src = "${src}/any2nix-website";
    nativeBuildInputs = [
      bun
      writableTmpDirAsHomeHook
    ];
    dontConfigure = true;
    dontFixup = true;
    buildPhase = ''
      bun install --frozen-lockfile --no-progress
    '';
    installPhase = ''
      mkdir -p $out
      cp -r node_modules $out/
    '';
    outputHash = "sha256-uQwopz6lzrGXXFezOtG/z+WUSUQxnP0GTHLAIazcBqw=";
    outputHashAlgo = "sha256";
    outputHashMode = "recursive";
  };
in
rustPlatform.buildRustPackage (finalAttrs: {
  inherit pname version src;
  __structuredAttrs = true;
  cargoHash = "sha256-k+7FXcyn5hdW3da9xFMePaZZ90ET3zrq0HtSHgGdS0I=";
  buildAndTestSubdir = "any2nix-website";
  nativeBuildInputs = [
    bun
    writableTmpDirAsHomeHook
  ];
  preBuild = ''
    cp -r --no-preserve=mode ${node_modules}/node_modules any2nix-website/
    cd any2nix-website
    bun build assets/js/index.js --outdir dist --minify
    bun build assets/css/index.css --outdir dist --minify
    rm -rf node_modules
    cd ..
  '';
  passthru = {
    tests = {
      inherit (nixosTests) any2nix-website;
    };
    updateScript = nix-update-script {
      extraArgs = [ "--version-regex=${pname}-v(.*)" ];
    };
  };
  meta = {
    description = "Web interface for translating from various formats to Nix";
    homepage = "https://tangled.org/gs-101.dev/any2nix";
    changelog = "https://tangled.org/gs-101.dev/any2nix/tags/${finalAttrs.src.tag}";
    license = with lib.licenses; [
      gpl3Plus
    ];
    mainProgram = "any2nix-website";
    maintainers = with lib.maintainers; [
      gs-101
    ];
  };
})
