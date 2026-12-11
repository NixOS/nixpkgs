{
  lib,
  stdenvNoCC,
  fetchurl,
  installFonts,
  p7zip,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "rounded-mgenplus";
  version = "20150602";

  src = fetchurl {
    url = "mirror://osdn/users/8/8598/${finalAttrs.pname}-${finalAttrs.version}.7z";
    hash = "sha256-7OpnZJc9k5NiOPHAbtJGMQvsMg9j81DCvbfo0f7uJcw=";
  };

  sourceRoot = ".";

<<<<<<< HEAD
<<<<<<< HEAD
  __srtucturedAttrs = true;
=======
<<<<<<< HEAD
  __srtucturedAttrs = true;
=======
  __structuredAttrs = true;
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  __structuredAttrs = true;
=======
  __srtucturedAttrs = true;
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  strictDeps = true;

  nativeBuildInputs = [
    installFonts
    p7zip
  ];

  meta = {
    description = "Japanese font based on Rounded M+ and Noto Sans Japanese";
    homepage = "http://jikasei.me/font/rounded-mgenplus/";
    license = lib.licenses.ofl;
    platforms = lib.platforms.all;
    maintainers = with lib.maintainers; [
      mnacamura
      shadowrz
    ];
  };
})
