{
  lib,
  buildNimPackage,
  fetchFromCodeberg,
  nixosTests,
  unstableGitUpdater,
}:
buildNimPackage (finalAttrs: {
  pname = "shitter";
  version = "2026.12.26-unstable-2026-12-26";

  src = fetchFromCodeberg {
    owner = "shitter";
    repo = "shitter";
    rev = "742ac38c44ddf4a794926b1da26d44c75d9f90af";
    hash = "sha256-e3BHFNpfJGXZQfHtPwVIjHzFs7vYeCJ/tcKfRySvoTo=";
  };

  lockFile = ./lock.json;

  nimFlags = [
    "-d:gitHash=${finalAttrs.src.rev}"
    "-d:gitDate=1970-01-01"
  ];

  postBuild = ''
    nim compile ${toString finalAttrs.nimFlags} -r tools/gencss
    nim compile ${toString finalAttrs.nimFlags} -r tools/rendermd
  '';

  postInstall = ''
    mkdir -p $out/share/nitter
    cp -r public $out/share/nitter/public
  '';

  passthru = {
    tests = { inherit (nixosTests) nitter; };
    updateScript = unstableGitUpdater { };
  };

  meta = {
    homepage = "https://codeberg.org/shitter/shitter";
    description = "Alternative Twitter front-end. Fork of nitter.";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [
      uku3lig
    ];
    mainProgram = "nitter";
  };
})
