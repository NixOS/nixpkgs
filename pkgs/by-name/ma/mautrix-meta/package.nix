{
  lib,
  mkMautrixBridge,
  nixosTests,
  # Use goolm, the pure-Go implementation of the Olm protocol, for end-to-end
  # encryption. goolm is the default upstream since December 2026; set this to
  # false to use libolm instead.
  withGoolm ? true,
}:

mkMautrixBridge (finalAttrs: {
  pname = "mautrix-meta";
  version = "26.11";
  tag = "v0.2611.0";
  hash = "sha256-cyA8zi+jrOC6SCRXSb2RNmqpZkpVzXShrHnCCoxPwJs=";
  vendorHash = "sha256-sootqoQ0F6TjYnWYbXws2Nu6puCTA31oEtBN8F7lkQ8=";

  inherit withGoolm;

  subPackages = [
    "cmd/mautrix-meta"
    "cmd/mautrix-instagram"
  ];

  passthru.tests = {
    inherit (nixosTests)
      mautrix-meta-postgres
      mautrix-meta-sqlite
      ;
  };

  meta = {
    description = "Matrix-Meta puppeting bridge";
    license = lib.licenses.agpl3Plus;
    maintainers = with lib.maintainers; [
      eyjhb
      sumnerevans
      logn
    ];
  };
})
