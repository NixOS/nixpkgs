{
  lib,
  stdenv,
  fetchFromGitHub,
  kdePackages,
  libzip,
  shared-mime-info,
  cmake,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "kde-thumbnailer-apk";
  version = "2.0";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "z3ntu";
    repo = "kde-thumbnailer-apk";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ANh9K6NLN261ByAays4Oh2CC7vnf/qLoLf9VlEENLv4=";
  };

  dontWrapQtApps = true;

  nativeBuildInputs = [
    cmake
    shared-mime-info
  ];

  buildInputs = [
    kdePackages.kio
    libzip
  ];

  meta = {
    description = "Preview image generator plugin for Android Application Package files";
    homepage = "https://github.com/z3ntu/kde-thumbnailer-apk";
    license =
      with lib.licenses;
      OR [
        gpl2Only
        gpl3Only
        gpl3Plus
      ]; # LicenseRef-KDE-Accepted-GPL
    maintainers = with lib.maintainers; [ faretek ];
  };
})
