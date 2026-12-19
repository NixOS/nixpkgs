{
  lib,
  stdenv,
  fetchurl,
  gnome,
  libxslt,
  libxml2,
  meson,
  ninja,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "mobile-broadband-provider-info";
  version = "20261111";

  src = fetchurl {
    url = "mirror://gnome/sources/mobile-broadband-provider-info/${finalAttrs.version}/mobile-broadband-provider-info-${finalAttrs.version}.tar.xz";
    hash = "sha256-5ZHB0yfClpZLGumeb5RYlSsfjiczemvEs/Po5VAWoYI=";
  };

  nativeBuildInputs = [
    libxslt # for xsltproc
    libxml2 # for xmllint
    meson
    ninja
  ];

  passthru = {
    tests.pkg-config = testers.hasPkgConfigModules {
      package = finalAttrs.finalPackage;
    };
    updateScript = gnome.updateScript {
      packageName = "mobile-broadband-provider-info";
    };
  };

  meta = {
    description = "Mobile broadband service provider database";
    homepage = "https://gitlab.gnome.org/GNOME/mobile-broadband-provider-info";
    changelog = "https://gitlab.gnome.org/GNOME/mobile-broadband-provider-info/-/blob/${finalAttrs.version}/NEWS?ref_type=tags";
    license = lib.licenses.cc-pddc;
    teams = [ lib.teams.gnome ];
    platforms = lib.platforms.all;
    pkgConfigModules = [ "mobile-broadband-provider-info" ];
  };
})
