{
  lib,
  buildDotnetModule,
  dotnetCorePackages,
  fetchFromGitHub,
  fetchYarnDeps,
  writeText,
  yarnConfigHook,
  nodejs,
  ffmpeg,
  sqlite,
  icu,
  openssl,
  zlib,
  nixosTests,
  writers,
  python3Packages,
  nix,
  prefetch-yarn-deps,
}:

buildDotnetModule (finalAttrs: {
  pname = "chaptarr";
  version = "0.9.1000";

  src = fetchFromGitHub {
    owner = "Chaptarr";
    repo = "chaptarr";
    tag = "v${finalAttrs.version}";
    hash = "sha256-K2z+q7HR4q8tfMUPgKVZRnWTJSxthIimWZ9myiOpAGE=";
  };

  # The NuGet sources (including the Servarr Azure feeds) are declared in
  # src/NuGet.config. `passthru.fetch-deps` runs `dotnet nuget list source`
  # from the source root, so the file has to live there for it to see them.
  postPatch = ''
    mv src/NuGet.config NuGet.Config
  '';

  yarnOfflineCache = fetchYarnDeps {
    yarnLock = finalAttrs.src + "/yarn.lock";
    hash = "sha256-HCI2MQOQ+664Wtm/OxuIiQ/+zVVQX1JoELuLUnggkhU=";
  };

  nativeBuildInputs = [
    nodejs
    yarnConfigHook
  ];

  strictDeps = true;
  __structuredAttrs = true;

  # Webpack bundle, written to _output/UI
  preBuild = ''
    yarn --offline build
  '';

  projectFile = "src/NzbDrone.Console/Chaptarr.Console.csproj";
  nugetDeps = ./deps.json;
  dotnet-sdk = dotnetCorePackages.sdk_10_0;
  dotnet-runtime = dotnetCorePackages.aspnetcore_10_0;
  selfContainedBuild = false;
  executables = [ "Chaptarr" ];

  dotnetFlags = [
    "-p:TargetFramework=net10.0"
    "-p:RunAnalyzersDuringBuild=false"
    "-p:RunCodeAnalysis=false"
    "-p:PublishSingleFile=false"
  ];

  # Upstream reads package_info from the parent of the directory that holds the
  # binaries (which must be called "bin"). Declaring UpdateMethod=External turns
  # the built-in updater off, which cannot work in the read-only Nix store.
  installPath = "${placeholder "out"}/lib/chaptarr/bin";

  postInstall =
    let
      packageInfo = writeText "package_info" ''
        PackageVersion=${finalAttrs.version}
        PackageAuthor=[NixOS](https://nixos.org)
        UpdateMethod=External
      '';
    in
    ''
      cp -r _output/UI $out/lib/chaptarr/bin/UI
      ln -s ${packageInfo} $out/lib/chaptarr/package_info
    '';

  runtimeDeps = [
    sqlite
    icu
    openssl
    zlib
  ];

  # ffmpeg and ffprobe are looked up on PATH (upstream's Docker image ships them)
  makeWrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    (lib.makeBinPath [ ffmpeg ])
  ];

  # The upstream test suite is large and slow; not run here yet.
  doCheck = false;

  passthru = {
    tests = {
      inherit (nixosTests) chaptarr;
    };

    updateScript = writers.writePython3 "chaptarr-updater" {
      libraries = with python3Packages; [ requests ];
      makeWrapperArgs = [
        "--prefix"
        "PATH"
        ":"
        (lib.makeBinPath [
          nix
          prefetch-yarn-deps
        ])
      ];
    } ./update.py;
  };

  meta = {
    description = "Audiobook and eBook collection manager, a Readarr fork";
    homepage = "https://github.com/Chaptarr/chaptarr";
    changelog = "https://github.com/Chaptarr/chaptarr/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Only;
    mainProgram = "Chaptarr";
    maintainers = with lib.maintainers; [ iacapuca ];
    platforms = [ "x86_64-linux" ];
  };
})
