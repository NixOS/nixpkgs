{
  lib,
  mkMautrixBridge,
  # Use goolm, the pure-Go implementation of the Olm protocol, for end-to-end
  # encryption. goolm is the default upstream since December 2026; set this to
  # false to use libolm instead.
  withGoolm ? true,
}:

mkMautrixBridge {
  pname = "mautrix-linkedin";
  version = "26.11";
  tag = "v0.2611.0";
  hash = "sha256-If4IipwjrFEfAy84Ea2QWnynlbAHalX2vf3CszQaPYg=";
  vendorHash = "sha256-mjL+Dyq/f1A1nShVXo0TH5VxuVFNvsG45OnUSfpW6O0=";

  inherit withGoolm;

  meta = {
    description = "Matrix-LinkedIn DM puppeting bridge";
    license = lib.licenses.agpl3Plus;
    maintainers = with lib.maintainers; [
      logn
    ];
  };
}
