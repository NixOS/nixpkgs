{
  lib,
  stdenv,
  fetchurl,
  fig2dev,
  texliveSmall,
  asciidoc,
  imagemagick,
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
    stdenv.mkDerivation (
      finalAttrs:
      let
        build-manual-v6 = build-manual && lib.versions.major finalAttrs.version == "6";
        build-manual-v7 = build-manual && lib.versions.major finalAttrs.version == "7";
      in
      {
        pname = "ragel";
        inherit version;

        src = fetchurl {
          url = "https://www.colm.net/files/ragel/ragel-${finalAttrs.version}.tar.gz";
          inherit hash;
        };

        nativeBuildInputs =
          lib.optionals build-manual [
            fig2dev
          ]
          ++ lib.optionals build-manual-v6 [
            (texliveSmall.withPackages (ps: [ ps.comment ]))
          ]
          ++ lib.optionals build-manual-v7 [
            texliveSmall
            asciidoc
            imagemagick
          ];

        preBuild = lib.optionalString build-manual-v6 ''
          export HOME=$(mktemp -d)
        '';

        strictDeps = true;

        configureFlags = [
          "--with-colm=${colm}" # only handled by v7
        ]
        ++ lib.optionals build-manual [
          "--enable-manual"
        ];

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
      }
    );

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
