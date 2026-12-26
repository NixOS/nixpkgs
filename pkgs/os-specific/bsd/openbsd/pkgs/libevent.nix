{ lib, mkDerivation }:
mkDerivation {
  path = "lib/libevent";
  preInstall = ''
    mkdir -p $out/include
  '';

  meta = {
    description = "Event notification library";
    license =
      with lib.licenses;
      AND [
        bsd3
        isc # evbuffer_new.3
      ];
  };
}
