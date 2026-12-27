{
  lib,
  stdenv,
  xcbuildHook,
  fetchFromGitHub,
  ibtool,
  apple-sdk_26,
  zlib,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "notational-velocity";
  version = "2.5.2";
  src = fetchFromGitHub {
    owner = "scrod";
    repo = "nv";
    rev = "v${finalAttrs.version}";
    hash = "sha256-4GtsKxthmLBgpxg4aT2ky/VZVbrrFuYeYBkXHpGbjuo=";
  };

  nativeBuildInputs = [
    xcbuildHook
    ibtool
  ];
  buildInputs = [
    apple-sdk_26
    zlib
  ];
  xcbuildFlags = [
    "-configuration"
    "Deployment"
  ];

  postPatch = ''
    substituteInPlace Notation.xcodeproj/project.pbxproj \
      --replace-fail 'lastKnownFileType = image.png;' 'lastKnownFileType = file;' \
      --replace-fail 'lastKnownFileType = image.tiff;' 'lastKnownFileType = file;'
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/Applications"
    cp -a "Products/Deployment/Notational Velocity.app" "$out/Applications/"
    runHook postInstall
  '';

  strictDeps = true;
  __structuredAttrs = true;

  meta = {
    description = "Modeless, mouseless Mac OS X note-taking application";
    homepage = "https://notational.net/";
    changelog = "https://github.com/scrod/nv/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ n8henrie ];
  };
})
