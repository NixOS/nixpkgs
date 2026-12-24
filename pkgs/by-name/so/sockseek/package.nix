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
  version = "3.1.0";
in
buildDotnetModule {
  pname = "sockseek";
  inherit version;

  src = fetchFromGitHub {
    owner = "fiso64";
    repo = "sockseek";
    rev = "v${version}";
    hash = "sha256-zNT0jQOvSgTTUB651MA+MOHMy3AP0+07v/qkvk5IMyk=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  projectFile = [
    "Sockseek.HelpGenerator/Sockseek.HelpGenerator.csproj"
    "Sockseek.Cli/Sockseek.Cli.csproj"
  ];
  nugetDeps = ./deps.json;
  runtimeDeps = [
    icu
    libgcc
    openssl
    (lib.getLib stdenv.cc.cc)
    zlib
  ];

  dotnet-sdk = dotnetCorePackages.sdk_10_0;
  dotnet-runtime = dotnetCorePackages.aspnetcore_10_0;
  dotnetBuildFlags = [
    "--property:OpenApiGenerateDocuments=false"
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
