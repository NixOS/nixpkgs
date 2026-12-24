# not a stable interface, do not reference outside the codex package but make a copy if you need
{
  lib,
  stdenv,
  fetchurl,
}:

{
  fetchLibrustyV8 =
    args:
    fetchurl {
      name = "librusty_v8-${args.version}";
      url = "https://github.com/openai/codex/releases/download/rusty-v8-v${args.version}/librusty_v8_ptrcomp_sandbox_release_${stdenv.hostPlatform.rust.rustcTarget}.a.gz";
      sha256 = args.shas.${stdenv.hostPlatform.rust.rustcTarget};
      meta = {
        inherit (args) version;
        sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
      };
    };

  fetchLibrustyV8SrcBinding =
    args:
    fetchurl {
      name = "src_binding-${args.version}";
      url = "https://github.com/openai/codex/releases/download/rusty-v8-v${args.version}/src_binding_ptrcomp_sandbox_release_${stdenv.hostPlatform.rust.rustcTarget}.rs";
      sha256 = args.shas.${stdenv.hostPlatform.rust.rustcTarget};
      meta = {
        inherit (args) version;
        sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
      };
    };
}
