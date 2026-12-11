{
  lib,
  buildDotnetModule,
  fetchFromGitHub,
  dotnetCorePackages,
  libkrb5,
  zlib,
  openssl,
  stdenv,
  callPackage,
}:

let
  plugins = [
    "ArchiSteamFarm.OfficialPlugins.ItemsMatcher"
    "ArchiSteamFarm.OfficialPlugins.MobileAuthenticator"
    "ArchiSteamFarm.OfficialPlugins.Monitoring"
    "ArchiSteamFarm.OfficialPlugins.SteamTokenDumper"
  ];
in
buildDotnetModule rec {
  pname = "archisteamfarm";
  # nixpkgs-update: no auto update
<<<<<<< HEAD
<<<<<<< HEAD
  version = "7.0.0.11";
=======
<<<<<<< HEAD
  version = "7.0.0.11";
=======
  version = "7.0.1.2";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "7.0.1.2";
=======
  version = "7.0.0.11";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "JustArchiNET";
    repo = "ArchiSteamFarm";
    tag = version;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-h8ovTyLB0qBQYcGZxAjJqFdRRGHHFUklqgWZIfRrBhc=";
=======
<<<<<<< HEAD
    hash = "sha256-h8ovTyLB0qBQYcGZxAjJqFdRRGHHFUklqgWZIfRrBhc=";
=======
    hash = "sha256-6fxQrJKUt9VWeWSvrpRk2o8yWMV30nCDY7sr9czhl8s=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-6fxQrJKUt9VWeWSvrpRk2o8yWMV30nCDY7sr9czhl8s=";
=======
    hash = "sha256-h8ovTyLB0qBQYcGZxAjJqFdRRGHHFUklqgWZIfRrBhc=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  dotnet-runtime = dotnetCorePackages.aspnetcore_11_0;
  dotnet-sdk = dotnetCorePackages.sdk_11_0;

  nugetDeps = ./deps.json;

  projectFile = [
    "ArchiSteamFarm"
  ]
  ++ plugins;
  testProjectFile = "ArchiSteamFarm.Tests";

  executable = "ArchiSteamFarm";
  installPath = "${placeholder "out"}/lib/ArchiSteamFarm";

  enableParallelBuilding = false;

  useAppHost = false;
  dotnetFlags = [
    # useAppHost doesn't explicitly disable this
    "-p:UseAppHost=false"
    "-p:RuntimeIdentifiers="
  ];
  dotnetBuildFlags = [
    "--framework=net11.0"
  ];
  dotnetInstallFlags = dotnetBuildFlags;

  runtimeDeps = [
    libkrb5
    zlib
    openssl
  ];

  # times out when trying to connect to something even with relaxed sandbox
  doCheck = stdenv.hostPlatform.isLinux;

  preInstall = ''
    dotnetProjectFiles=(ArchiSteamFarm)

    # A mutable path, with this directory tree must be set. By default, this would point at the nix store causing errors.
    makeWrapperArgs+=(
      --run 'mkdir -p ~/.config/archisteamfarm/{config,logs,plugins}'
      --set "ASF_PATH" "~/.config/archisteamfarm"
    )
  '';

  postInstall = ''
    buildPlugin() {
      echo "Publishing plugin $1"
      dotnet publish $1 -p:ContinuousIntegrationBuild=true -p:Deterministic=true \
        --output $out/lib/ArchiSteamFarm/plugins/$1 --configuration Release \
        --no-restore --no-build --runtime $dotnetRuntimeIds \
        $dotnetFlags $dotnetInstallFlags
    }

  ''
  + lib.concatMapStrings (p: "buildPlugin ${p}\n") plugins
  + ''

    chmod +x $out/lib/ArchiSteamFarm/ArchiSteamFarm.dll
    wrapDotnetProgram $out/lib/ArchiSteamFarm/ArchiSteamFarm.dll $out/bin/ArchiSteamFarm
    substituteInPlace $out/bin/ArchiSteamFarm \
      --replace-fail "exec " "exec dotnet "
  '';

  passthru = {
    # nix-shell maintainers/scripts/update.nix --argstr package archisteamfarm
    updateScript = ./update.sh;
    ui = callPackage ./web-ui { };
  };

  meta = {
    description = "Application with primary purpose of idling Steam cards from multiple accounts simultaneously";
    changelog = "https://github.com/JustArchiNET/ArchiSteamFarm/releases/tag/${src.tag}";
    homepage = "https://github.com/JustArchiNET/ArchiSteamFarm";
    license = lib.licenses.asl20;
    mainProgram = "ArchiSteamFarm";
    maintainers = with lib.maintainers; [ SuperSandro2000 ];
  };
}
