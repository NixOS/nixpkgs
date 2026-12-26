{
  lib,
  stdenv,
  fetchzip,
}:

{ version, src, ... }:

let
  prebuilts = {
    aarch64-linux = {
      triple = "aarch64-unknown-linux-gnu";
      hashes = {
        _0_16_0 = "sha256-SfFMHpT5Mde50X5axRT5yNJgz1j1XdyXNhbS4TKEmRs=";
      };
    };
    x86_64-linux = {
      triple = "x86_64-unknown-linux-gnu";
      hashes = {
        _0_16_0 = "sha256-nA4flLOlNSiAviGW1PI1Ja/H9FARtL6Eh2rQmNa9VPc=";
      };
    };
  };

  prebuilt =
    prebuilts.${stdenv.hostPlatform.system} or (throw ''
      livekit_ffi: no prebuilt library for ${stdenv.hostPlatform.system}.
      Declare its rust target triple in pkgs/development/compilers/dart/package-source-builders/livekit_ffi/default.nix.
    '');

  hashKey = "_" + (lib.replaceStrings [ "." "-" ] [ "_" "_" ] version);

  liblivekit_ffi = fetchzip {
    url = "https://github.com/livekit/rust-sdks/releases/download/livekit-ffi/v${version}/build-${prebuilt.triple}.zip";
    hash =
      prebuilt.hashes.${hashKey} or (throw ''
        Unsupported version of pub 'livekit_ffi': '${version}' on '${stdenv.hostPlatform.system}'
        Get sha256 of build-${prebuilt.triple}.zip
        from https://github.com/livekit/rust-sdks/tags, look for the tags starting with `livekit-ffi`.
        Define the version its hash in pkgs/development/compilers/dart/package-source-builders/livekit_ffi/default.nix.
      '');
  };
in
stdenv.mkDerivation {
  pname = "livekit_ffi";
  inherit version src;
  inherit (src) passthru;

  dontBuild = true;
  strictDeps = true;

  installPhase = ''
    runHook preInstall

    cp -r . -T "$out/"
    chmod -R u+w "$out"
    cp '${liblivekit_ffi}/liblivekit_ffi.so' "$out/${src.passthru.packageRoot or "."}/"

    runHook postInstall
  '';

  meta.sourceProvenance = [ lib.sourceTypes.binaryBytecode ];
}
