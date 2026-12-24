{
  lib,
  stdenvNoCC,
  fetchzip,
  installFonts,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "theano";
  version = "2.0";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchzip {
    url = "https://github.com/akryukov/theano/releases/download/v${finalAttrs.version}/theano-${finalAttrs.version}.otf.zip";
    stripRoot = false;
    hash = "sha256-9wnwHcRHB+AToOvGwZSXvHkQ8hqMd7Sdl26Ty/IwbPw=";
  };

  nativeBuildInputs = [ installFonts ];

  postInstall = ''
    mkdir -p $out/share/doc/theano-${finalAttrs.version}
    cp *.txt $out/share/doc/theano-${finalAttrs.version}
  '';

  meta = {
    homepage = "https://github.com/akryukov/theano";
    description = "Old-style font designed from historic samples";
    maintainers = with lib.maintainers; [
      raskin
      rycee
    ];
    license = lib.licenses.ofl;
    platforms = lib.platforms.all;
  };
})
