{
  lib,
  buildDotnetModule,
  dotnetCorePackages,
  fetchFromGitHub,
  stdenv,
}:

buildDotnetModule {
  pname = "certdump";
  version = "0-unstable-2026-11-11";

  src = fetchFromGitHub {
    owner = "secana";
    repo = "CertDump";
    rev = "04c53c1c7de2dff6a8b51841b2cc58b801ae0c0b";
    hash = "sha256-TATWOe60d71vTHt//Fo66zNBqRelwiE4XEvNkzKkuGE=";
  };

  dotnet-sdk = dotnetCorePackages.sdk_10_0;
  dotnet-runtime = dotnetCorePackages.runtime_10_0;

  patchPhase = ''
    substituteInPlace CertDump/CertDump.csproj \
      --replace-fail net5.0 net10.0
  '';

  projectFile = [ "CertDump.sln" ];
  nugetDeps = ./deps.json;

  selfContainedBuild = true;
  executables = [ "CertDump" ];

  dotnetFlags = [
    "-property:ImportByWildcardBeforeSolution=false"
  ];

  meta = {
    description = "Dump certificates from PE files in different formats";
    mainProgram = "CertDump";
    homepage = "https://github.com/secana/CertDump";
    longDescription = ''
      Cross-Platform tool to dump the signing certificate from a Portable Executable (PE) file.
    '';
    license = lib.licenses.asl20;
    maintainers = [ lib.maintainers.baloo ];
    broken = stdenv.hostPlatform.isDarwin;
  };
}
