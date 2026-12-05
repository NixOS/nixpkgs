{
  lib,
  fetchFromGitHub,
  makeBinaryWrapper,
  rustPlatform,
  buildNpmPackage,
  poppler-utils,
  libarchive,
  tzdata,
  nixosTests,
  nix-update-script,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "opdshelf";
  version = "0-unstable-2026-11-21";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "DanielPereod";
    repo = "opdshelf";
    rev = "3b9c292261a1be6bde4d2e964741376e286377aa";
    hash = "sha256-0aRFqxRSl0iN+KguHqeq8LUJcLgGVq6ta9GUQSfj+Sw=";
  };

  cargoHash = "sha256-rLMOyaTw7KCr395RF2vWF/6/yBJhQr9SazQKgaBnV9s=";

  nativeBuildInputs = [
    makeBinaryWrapper
  ];

  opdshelf-front = buildNpmPackage (frontFinalAttrs: {
    pname = "opdshelf-front";
    inherit (finalAttrs) version src;
    sourceRoot = frontFinalAttrs.src.name;

    npmDepsHash = "sha256-01HIwlKRN+rwFC4rqKcXSnZecWY9/DMtX/FAFP8AChM=";

    installPhase = ''
      runHook preInstall
      cp -r static $out
      runHook postInstall
    '';
  });

  preBuild = ''
    rm -rf static
    cp -r ${finalAttrs.opdshelf-front} static
  '';

  postFixup = ''
    wrapProgram $out/bin/opdshelf \
      --set TZDIR ${tzdata}/share/zoneinfo \
      --prefix PATH : ${
        lib.makeBinPath [
          poppler-utils
          libarchive
        ]
      }
  '';

  passthru = {
    tests = { inherit (nixosTests) opdshelf; };
    updateScript = nix-update-script {
      extraArgs = [
        "--version=branch"
        "--subpackage"
        "opdshelf-front"
      ];
    };
  };

  meta = {
    description = "Self-hosted OPDS server for an eBook library";
    homepage = "https://github.com/DanielPereod/opdshelf";
    license = lib.licenses.mit;
    mainProgram = "opdshelf";
    maintainers = with lib.maintainers; [ skilletfun ];
    platforms = lib.platforms.all;
  };
})
