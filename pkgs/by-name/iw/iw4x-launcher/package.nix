{
  lib,
  fetchFromGitHub,
  stdenv,
  build2,
  bpkg,
  fetchurl,
}:

let
  bpkgArchives = import ./dependencies.nix { inherit lib fetchurl; };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "iw4x-launcher";
  version = "1.1.8";

  src = fetchFromGitHub {
    owner = "iw4x";
    repo = "launcher";
    tag = "v${finalAttrs.version}";
    hash = "sha256-b8NCUZ/In5RuIKFLElEoW30118EA/0D8JUoiLtNaJuM=";
  };

  strictDeps = true;

  # At the moment there is a hard requirement for the executable to be in the game directory, which breaks with the nix store.
  # Until this has changed upstream, patch out that requirement.
  postPatch = ''
    substituteInPlace launcher/launcher/launcher.cxx \
      --replace-fail 'path d (self_path ().parent_path ());' \
                     'path d (current_path ());'
  '';

  nativeBuildInputs = [
    build2
    bpkg
  ];

  configurePhase = ''
    runHook preConfigure

    bpkg create -d build-dir cc config.cxx="$CXX" config.install.root="$out"

    runHook postConfigure
  '';

  buildPhase =
    let
      archivePath = archive: "bpkg-packages/${archive.name}";
      stageArchive =
        archive: "ln -s ${lib.escapeShellArg archive.path} ${lib.escapeShellArg (archivePath archive)}";
      # The '?' prefix tells bpkg to build a package only if it is needed.
      packageArgument =
        archive: (lib.optionalString (archive.dependency or false) "?") + archivePath archive;
    in
    ''
      runHook preBuild

      # bpkg expects the original archive names, not the hash-prefixed Nix paths.
      mkdir -p bpkg-packages
      ${lib.concatMapStringsSep "\n" stageArchive bpkgArchives}

      # Give the dependencies as inputs.
      bpkg build --yes -d build-dir \
        ${lib.escapeShellArgs (map packageArgument bpkgArchives)} \
        launcher/

      runHook postBuild
    '';

  doCheck = true;

  checkPhase = ''
    runHook preCheck

    bpkg test -d build-dir launcher

    runHook postCheck
  '';

  installPhase = ''
    runHook preInstall

    bpkg install -d build-dir launcher config.install.root="$out"

    runHook postInstall
  '';

  meta = {
    description = "Official launcher for the IW4x mod";
    longDescription = "IW4x allows you to relive Call of Duty: Modern Warfare 2 (2009) in a secure environment with expanded modding capabilities";
    homepage = "https://iw4x.io";
    downloadPage = "https://github.com/iw4x/launcher";
    changelog = "https://github.com/iw4x/launcher/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ andrewfield ];
    mainProgram = "iw4x-launcher";
    platforms = lib.platforms.linux;
    broken = stdenv.hostPlatform.isDarwin;
  };
})
