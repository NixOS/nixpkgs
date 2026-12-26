# Prebuilt V8 static library for lightpanda. Synced with lightpanda's pin by
# ./update.sh.
{
  lib,
  stdenv,
  fetchurl,
}:

let
  tag = "v0.6.4";
  v8Version = "15.5.35.13";
  assets = {
    aarch64-darwin = {
      name = "macos_aarch64";
      hash = "sha256-zhkb5ef3yJqCCVfCxzy5R+iK3DwQi4SlxfzjL/IWfXY=";
    };
    aarch64-linux = {
      name = "linux_aarch64";
      hash = "sha256-7aNirIJFnutzyh1dD8kl1Jee/8KQ84ZB/MGIyelEBhI=";
    };
    x86_64-linux = {
      name = "linux_x86_64";
      hash = "sha256-sZhih4IsZObQ09TOusoFBPtLcsG3quavBPpu5bmIWwg=";
    };
  };
  asset = assets.${stdenv.hostPlatform.system};
in
fetchurl {
  url = "https://github.com/lightpanda-io/zig-v8-fork/releases/download/${tag}/libc_v8_${v8Version}_${asset.name}.a";
  inherit (asset) hash;
  meta = {
    license = lib.licenses.bsd3;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
}
