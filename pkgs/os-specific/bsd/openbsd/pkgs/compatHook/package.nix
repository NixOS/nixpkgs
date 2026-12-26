{
  lib,
  stdenv,
  makeSetupHook,
  compat,
}:

makeSetupHook {
  name = "openbsd-compat-hook";
  substitutions = {
    inherit compat;
    inherit (stdenv.cc) suffixSalt;
  };
  meta = {
    description = "Setup hook for OpenBSD compatibility headers on Linux";
    license = lib.licenses.mit;
    inherit (compat.meta) platforms;
  };
} ./setup-hook.sh
