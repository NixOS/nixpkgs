{
  lib,
  mkMautrixBridge,
  # Use goolm, the pure-Go implementation of the Olm protocol, for end-to-end
  # encryption. goolm is the default upstream since December 2026; set this to
  # false to use libolm instead.
  withGoolm ? true,
}:

mkMautrixBridge {
  pname = "mautrix-twitter";
  version = "26.12";
  tag = "v0.2612.0";
  hash = "sha256-imHQstzCJxu+QdQoNTz4vzDmzZSGgVj5qijrua5N2OU=";
  vendorHash = "sha256-dkPsNG0EzEf8eI/jLRvY9AutA0M22KLLgN4MtiOENvE=";

  inherit withGoolm;

  meta = {
    description = "Matrix-Twitter DM puppeting bridge";
    license = lib.licenses.agpl3Plus;
    maintainers = with lib.maintainers; [
      logn
    ];
  };
}
