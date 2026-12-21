{ mkDerivation }:
mkDerivation {
  path = "lib/libkvm";

  libcMinimal = true;

  meta = {
    description = "Library for accessing kernel memory";
  };
}
