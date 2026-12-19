{
  fetchurl,
  lib,
  stdenv,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "jikes";
  version = "1.22";

  # Using source tarball because we can use 'mirror://', and also compare the hash against Guix's
  src = fetchurl {
    url = "mirror://sourceforge/jikes/Jikes/${finalAttrs.version}/jikes-${finalAttrs.version}.tar.bz2";
    sha256 = "1qqldrp74pzpy5ly421srqn30qppmm9cvjiqdngk8hf47dv2rc0c";
  };

  meta = {
    description = "Java source-to-bytecode compiler written in C++";
    homepage = "https://jikes.sourceforge.net/";
    maintainers = [ ];
    license = lib.licenses.ipl10;
    platforms = lib.platforms.unix;
    mainProgram = "jikes";
  };
})
