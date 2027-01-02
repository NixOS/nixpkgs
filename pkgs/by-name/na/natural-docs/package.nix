{
  stdenv,
  sqlite,
  dotnetCorePackages,
  buildDotnetModule,
  fetchFromGitHub,
  lib,
}:

buildDotnetModule (finalAttrs: {
  pname = "natural-docs";
  version = "2.4";

  src = fetchFromGitHub {
    owner = "NaturalDocs";
    repo = "NaturalDocs";
    tag = "Version_${finalAttrs.version}";
    hash = "sha256-x7+FKczAfKH6+cyZzR4FwdVP9s71ge0v3Kn60meCzJ4=";
  };

  projectFile = "CLI/CLI.csproj";
  dotnet-sdk = dotnetCorePackages.sdk_10_0;
  dotnet-runtime = dotnetCorePackages.runtime_10_0;
  runtimeDeps = [ sqlite ];
  dotnetFlags = [
    "-property:Platform=${
      {
        "aarch64-darwin" = "macOS_ARM64";
        "aarch64-linux" = "Linux_ARM64";
        "x86_64-darwin" = "macOS_x64";
        "x86_64-linux" = "Linux_x64";
      }
      .${stdenv.hostPlatform.system}
    }"
  ];
  postFixup = ''
    # symlink to the old wrapped binary name
    ln -s $out/bin/naturaldocs $out/bin/NaturalDocs
  '';

  meta = {
    description = "Documentation generator for multiple programming languages";
    longDescription = ''
      Natural Docs is an open source documentation generator for multiple
      programming languages. You document your code in a natural syntax that
      reads like plain English. Natural Docs then scans your code and builds
      high-quality HTML documentation from it.
    '';
    homepage = "https://naturaldocs.org";
    license = lib.licenses.agpl3Only;
    maintainers = [
      lib.maintainers.nkpvk
      lib.maintainers.Mop-u
    ];
    mainProgram = "naturaldocs";
    platforms = [
      "aarch64-darwin"
      "aarch64-linux"
      "x86_64-darwin"
      "x86_64-linux"
    ];
  };
})
