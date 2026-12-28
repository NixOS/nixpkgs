{
  lib,
  stdenvNoCC,
  fetchurl,
  installFonts,
}:
stdenvNoCC.mkDerivation {
  name = "tempora-lgc";

  __structuredAttrs = true;
  strictDeps = true;

  srcs = [
    (fetchurl {
      url = "http://www.ttfotf.com/download-font/tempora-lgc-unicode-bold-italic.otf";
      sha256 = "1yfbi62j6gjmzglxz29m6x6lxqpxghcqjjh916qn8in74ba5v0gq";
    })
    (fetchurl {
      url = "http://www.ttfotf.com/download-font/tempora-lgc-unicode-bold.otf";
      sha256 = "0bfbl1h9h1022km2rg1zwl9lpabhnwdsvzdp0bwmf0wbm62550cp";
    })
    (fetchurl {
      url = "http://www.ttfotf.com/download-font/tempora-lgc-unicode-italic.otf";
      sha256 = "10m9j4bvr6c4zp691wxm4hvzhph2zlfsxk1nmbsb9vn1i6vfgz04";
    })
    (fetchurl {
      url = "http://www.ttfotf.com/download-font/tempora-lgc-unicode.otf";
      sha256 = "0iwa8wyydcpjss6d1jy4jibqxpvzph4vmaxwwmndpsqy1fz64y9i";
    })
  ];

  dontUnpack = true;

  preInstall = ''
    for src in "''${srcs[@]}"; do
      cp "$src" "$(stripHash "$src")"
    done
  '';

  nativeBuildInputs = [ installFonts ];

  outputHashAlgo = "sha256";
  outputHashMode = "recursive";
  outputHash = "sha256-oFKMLz+rosPxOfo2aI+wl91W45CnQpEEWEIWbyr5wiA=";

  meta = {
    description = "Tempora font";
    license = lib.licenses.gpl2;
    maintainers = [ lib.maintainers.raskin ];
  };
}
