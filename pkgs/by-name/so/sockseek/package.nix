{
  buildDotnetModule,
  fetchFromGitHub,
  icu,
  libgcc,
  openssl,
  stdenv,
  zlib,
  dotnetCorePackages,
  lib,
  nix-update-script,
}:
let
  version = "4.1.0";
in
buildDotnetModule {
  pname = "sockseek";
  inherit version;

  src = fetchFromGitHub {
    owner = "fiso64";
    repo = "sockseek";
    rev = "v${version}";
    hash = "sha256-x21A5aIqIaoqkNe/39OE3B4kwh7tTqNXjkEN2CnOQq0=";
  };
  postPatch = ''
    substituteInPlace Directory.Build.props \
      --replace-fail \
        '<VersionPrefix>' \
        '<RestoreForceEvaluate>true</RestoreForceEvaluate><VersionPrefix>'
  '';

  strictDeps = true;
  __structuredAttrs = true;

  projectFile = "Sockseek.Cli/Sockseek.Cli.csproj";
  nugetDeps = ./deps.json;
  runtimeDeps = [
    icu
    libgcc
    openssl
    (lib.getLib stdenv.cc.cc)
    zlib
  ];

  dotnet-sdk = dotnetCorePackages.sdk_11_0;
  dotnet-runtime = dotnetCorePackages.aspnetcore_11_0;
  dotnetFlags = [
    "-p:OpenApiGenerateDocuments=false"
    "-p:SkipNixSettingsGeneration=true"
    "-p:DeterministicSourcePaths=false"
    "-p:SkipWebUiBuild=true"
  ];
  executables = [ "sockseek" ];

  passthru = {
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Advanced download tool for Soulseek, soon a client";
    homepage = "https://github.com/fiso64/sockseek";
    license = lib.licenses.agpl3Plus;
    platforms = lib.platforms.unix;
    maintainers = [ lib.maintainers.kfears ];
    mainProgram = "sockseek";
  };
}
