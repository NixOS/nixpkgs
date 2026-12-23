{
  lib,
  stdenv,
  fetchurl,
  fig2dev,
  texliveSmall,
  ghostscript,
  colm,
  build-manual ? false,
}:

let
  generic =
    {
      version,
      hash,
      broken ? false,
      license,
    }:
    stdenv.mkDerivation (finalAttrs: {
      pname = "ragel";
      inherit version;

      src = fetchurl {
        url = "https://www.colm.net/files/ragel/ragel-${finalAttrs.version}.tar.gz";
        inherit hash;
      };

      nativeBuildInputs = lib.optionals build-manual [
        fig2dev
        ghostscript
        texliveSmall
      ];

      strictDeps = true;

      preConfigure = lib.optionalString build-manual ''
        sed -i "s/build_manual=no/build_manual=yes/g" DIST
      '';

      configureFlags = [ "--with-colm=${colm}" ];

      env.NIX_CFLAGS_COMPILE = lib.optionalString stdenv.cc.isGNU "-std=gnu++98";

      doCheck = true;

      enableParallelBuilding = true;

      __structuredAttrs = true;

      meta = {
        homepage = "https://www.colm.net/open-source/ragel/";
        description = "State machine compiler";
        mainProgram = "ragel";
        inherit broken license;
        platforms = lib.platforms.unix;
        maintainers = with lib.maintainers; [ pSub ];
      };
    });

in

{
  ragelStable = generic {
    version = "6.10";
    hash = "sha256-XxVu22XSC4VtY43Z7i37QyhZFNmqK27HedrAJwzVbD8=";
    license = lib.licenses.gpl2;
  };

  ragelDev = generic {
    version = "7.0.0.12";
    hash = "sha256-OZnvl/sQiznRHZuWmG9eBcdL2V3o3UdDAdhsWsqIenQ=";
    license = lib.licenses.mit;
    broken = stdenv.hostPlatform.isDarwin;
  };
}
