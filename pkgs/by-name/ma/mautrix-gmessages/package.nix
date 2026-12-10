{
  lib,
  mkMautrixBridge,
  # Use goolm, the pure-Go implementation of the Olm protocol, for end-to-end
  # encryption. goolm is the default upstream since December 2026; set this to
  # false to use libolm instead.
  withGoolm ? true,
}:

mkMautrixBridge (finalAttrs: {
  pname = "mautrix-gmessages";
  version = "26.12";
  tag = "v0.2612.0";
  hash = "sha256-MZkPllaHRn/mg7jhYAYAOs450SyzVA8ZtGGTAZCZhm8=";
  vendorHash = "sha256-AhaFI0sYuShUsZx+PhDiemUiAo1ZCexZMABUiA9Kuk0=";

  inherit withGoolm;

  meta = {
    description = "Matrix-Google Messages puppeting bridge";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [
      sumnerevans
      logn
    ];
  };
})
