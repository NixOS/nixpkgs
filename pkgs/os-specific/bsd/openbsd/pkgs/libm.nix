{ mkDerivation }:

mkDerivation {
  path = "lib/libm";

  libcMinimal = true;

  outputs = [
    "out"
    "man"
  ];

  extraPaths = [ "sys" ];

  meta = {
    description = "Mathematical functions for the OpenBSD C library";
  };
}
