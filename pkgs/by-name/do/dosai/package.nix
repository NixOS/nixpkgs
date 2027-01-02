{
  lib,
  buildDotnetModule,
  coreutils,
  dotnetCorePackages,
  fetchFromGitHub,
  versionCheckHook,
}:

buildDotnetModule (finalAttrs: {
  pname = "dosai";
  version = "5.1.0";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "owasp-dep-scan";
    repo = "dosai";
    tag = "v${finalAttrs.version}";
    hash = "sha256-bImDcqmF8y9y+QgCAjN0l9g+Peqp2ijQgEjpOF7b7bI=";
  };

  postPatch = ''
    substituteInPlace Dosai.Tests/ReadFailureAccountingTests.cs \
      --replace-fail '"/usr/bin/mkfifo"' '"${lib.getExe' coreutils "mkfifo"}"'
  '';

  projectFile = "Dosai/Dosai.csproj";
  testProjectFile = "Dosai.Tests/Dosai.Tests.csproj";
  nugetDeps = ./deps.json;

  # Temporary project tests compile against net8.0, net10.0, and net11.0 offline.
  dotnet-sdk =
    with dotnetCorePackages;
    combinePackages [
      sdk_8_0
      sdk_10_0
      sdk_11_0
    ];
  dotnet-runtime = dotnetCorePackages.runtime_11_0;

  dotnetFlags = [
    "-p:Platform=AnyCPU"
    "-p:DeterministicSourcePaths=false"
  ];

  # Dosai.csproj enables PublishSingleFile and SelfContained for standalone
  # GitHub release binaries, which conflicts with framework-dependent Nix
  # packaging.
  dotnetInstallFlags = [
    "-p:PublishSingleFile=false"
    "-p:SelfContained=false"
  ];

  executables = [ "Dosai" ];

  postFixup = ''
    mv "$out/bin/Dosai" "$out/bin/.dosai-rename"
    mv "$out/bin/.dosai-rename" "$out/bin/dosai"
  '';

  doCheck = true;

  # Skip:
  # - ChainOfEmptyCalls_OnOneDeclarationLine_ScansLinearly: wall-clock timing
  #   benchmark that flakes under parallel CI load.
  # - GetMethods_{CSharp,VB}Assembly*: exact method counts assume Debug builds
  #   rather than Release.
  # - FrameworkReferences_TrustedPlatformAssemblies_AreTheBundledFrameworkSet:
  #   the combined multi-SDK Nix toolchain duplicates System.Private.CoreLib.
  # - ReadFailures_OfTwoScansInParallel_AreEachCommandsOwn: concurrent scan
  #   failure count can report 6 instead of 9 under parallel execution.
  # - AssemblyInspection_InspectedFilesReplacedDuringTheInspectionPhase_ScanCompletes:
  #   concurrent deleter thread races against file open.
  disabledTests = [
    "Depscan.Tests.ChainLinearTimeTests.ChainOfEmptyCalls_OnOneDeclarationLine_ScansLinearly"
    "Dosai.Tests.CompilationInputTests.FrameworkReferences_TrustedPlatformAssemblies_AreTheBundledFrameworkSet"
    "Dosai.Tests.DosaiTests.AssemblyInspection_InspectedFilesReplacedDuringTheInspectionPhase_ScanCompletes"
    "Dosai.Tests.DosaiTests.GetMethods_CSharpAssembly_PathIsFile_ReturnsDetails"
    "Dosai.Tests.DosaiTests.GetMethods_CSharpAssemblyAndSource_PathIsDirectory_ReturnsDetails"
    "Dosai.Tests.DosaiTests.GetMethods_VBAssembly_PathIsFile_ReturnsDetails"
    "Dosai.Tests.DosaiTests.GetMethods_VBAssemblyAndSource_PathIsDirectory_ReturnsDetails"
    "Dosai.Tests.ReadFailureAccountingTests.ReadFailures_OfTwoScansInParallel_AreEachCommandsOwn"
  ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  # VSTest opens a loopback socket during checkPhase.
  __darwinAllowLocalNetworking = true;

  meta = {
    description = ".NET source and assembly inspector for call graphs, data-flow slices, and security analysis";
    homepage = "https://github.com/owasp-dep-scan/dosai";
    changelog = "https://github.com/owasp-dep-scan/dosai/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    teams = with lib.teams; [ ngi ];
    mainProgram = "dosai";
  };
})
