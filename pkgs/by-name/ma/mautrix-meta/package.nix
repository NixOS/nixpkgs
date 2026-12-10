{
  lib,
  mkMautrixBridge,
  nixosTests,
  # This option enables the use of an experimental pure-Go implementation of the
  # Olm protocol instead of libolm for end-to-end encryption. Using goolm is not
  # recommended by the mautrix developers, but they are interested in people
  # trying it out in non-production-critical environments and reporting any
  # issues they run into.
  withGoolm ? false,
}:

mkMautrixBridge {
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
}
