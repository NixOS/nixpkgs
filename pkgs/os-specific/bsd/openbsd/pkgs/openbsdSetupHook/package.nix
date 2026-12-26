{
  lib,
  makeSetupHook,
}:

makeSetupHook {
  name = "openbsd-setup-hook";
  meta = {
    description = "Setup hook for building OpenBSD base system packages";
    license = lib.licenses.mit;
  };
} ./setup-hook.sh
