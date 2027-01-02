{
  lib,
  stdenv,
  fetchurl,
}:

fetchurl rec {
  pname = "librusty_v8";
  # Must be the version of the `v8` crate in ShojiWM's Cargo.lock
  version = "142.2.0";
  url = "https://github.com/denoland/rusty_v8/releases/download/v${version}/librusty_v8_release_${stdenv.hostPlatform.rust.rustcTarget}.a.gz";
  hash =
    {
      x86_64-linux = "sha256-xHmofo8wTNg88/TuC2pX2OHDRYtHncoSvSBnTV65o+0=";
      aarch64-linux = "sha256-24q6wX8RTRX1tMGqgcz9/wN3Y+hWxM2SEuVrYhECyS8=";
    }
    .${stdenv.hostPlatform.system}
      or (throw "shojiwm: no prebuilt librusty_v8 for ${stdenv.hostPlatform.system}");
  meta.sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
}
