{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  buildDotnetModule,
  dotnetCorePackages,
  powershell,
  darwin,
  glibcLocales,
  gitMinimal,
  versionCheckHook,
  nix-update-script,
}:
buildDotnetModule.override
  {
    addNuGetDeps = dotnetCorePackages.addNuGetDeps.override {
      # ICSharpCode.Decompiler.csproj has a pinned reference to Microsoft.NETCore.App.Ref 8.0.0
      fetchNupkg = dotnetCorePackages.fetchNupkg.override { allowSdkPackages = true; };
    };
  }
  (finalAttrs: {
    pname = "ilspycmd";
    version = "11.2";

    src = fetchFromGitHub {
      owner = "icsharpcode";
      repo = "ILSpy";
      tag = "v${finalAttrs.version}";
      hash = "sha256-NM07ChDUnMZI3xHD2qD+/oqYLtsK5waUmT8BAVwhQYg=";
      deepClone = true;
      leaveDotGit = false;

      postCheckout = ''
        git -C "$out" rev-parse HEAD^{commit} > "$out/.githead"

        baseCommit="$(grep '$baseCommit = ' "$out/BuildTools/update-assemblyinfo.ps1" | cut -d' ' -f3 | tr -d '";')"
        git -C "$out" rev-list --count "$baseCommit..HEAD" 2>&1 > "$out/.gitrevcount"

        cp "$out/.git/config" "$out/.gitconfig"
      '';
    };

    postPatch = ''
      # trick git into thinking there's a repo
      # and populate .git with the minimal necessary
      # info to make the version scripts happy
      mkdir -p .git/{objects,refs/heads}
      cp .githead .git/refs/heads/master
      mv .gitconfig .git/config
      echo "ref: refs/heads/master" > .git/HEAD

      sed -i 's/git rev-parse HEAD^{commit}/cat .githead/' ICSharpCode.Decompiler/ICSharpCode.Decompiler.csproj
      sed -i 's/git rev-list --count "$baseCommit..HEAD" 2>&1/cat .gitrevcount/' BuildTools/update-assemblyinfo.ps1
    '';

    nativeBuildInputs = [
      gitMinimal
      powershell
    ]
    ++ lib.optionals stdenvNoCC.hostPlatform.isDarwin [
      darwin.autoSignDarwinBinariesHook
    ];

    # https://github.com/NixOS/nixpkgs/issues/38991
    # bash: warning: setlocale: LC_ALL: cannot change locale (en_US.UTF-8)
    env.LOCALE_ARCHIVE = lib.optionalString stdenvNoCC.hostPlatform.isLinux "${glibcLocales}/lib/locale/locale-archive";

    dotnet-sdk =
      with dotnetCorePackages;
      combinePackages [
        sdk_10_0
        sdk_11_0
      ];

    dotnet-runtime =
      with dotnetCorePackages;
      combinePackages [
        runtime_10_0
        runtime_11_0
      ];

    projectFile = "ICSharpCode.ILSpyCmd/ICSharpCode.ILSpyCmd.csproj";
    nugetDeps = ./deps.json;

    # see: https://github.com/tunnelvisionlabs/ReferenceAssemblyAnnotator/issues/94
    linkNugetPackages = true;

    # see: https://github.com/NixOS/nixpkgs/issues/454432
    dotnetRestoreFlags = [ "--force-evaluate" ];

    testProjectFile = "ICSharpCode.ILSpyCmd.Tests/ICSharpCode.ILSpyCmd.Tests.csproj";

    # https://github.com/NixOS/nixpkgs/issues/574244
    # The current dotnetCheckPhase does not support Microsoft.Testing.Platform tests
    # The following flags get passed through to the test binary and cause it to error
    # Remove them for now until the hook is updated to add support.
    postBuild = ''
      eval "$(declare -f dotnetCheckPhase | sed \
          -e 's|--logger "console;verbosity=normal"||' \
          -e 's|-maxcpucount:"\$maxCpuFlag"||')"
    '';

    doCheck = true;

    nativeCheckInputs = [ versionCheckHook ];
    doInstallCheck = true;

    passthru.updateScript = nix-update-script { };

    meta = {
      description = "Tool for decompiling .NET assemblies and generating portable PDBs";
      mainProgram = "ilspycmd";
      homepage = "https://github.com/icsharpcode/ILSpy";
      changelog = "https://github.com/icsharpcode/ILSpy/releases/tag/${finalAttrs.src.tag}";
      license = with lib.licenses; [
        mit
        # third party dependencies
        mspl
        asl20
      ];
      platforms = [
        "aarch64-linux"
        "x86_64-linux"
        "aarch64-darwin"
      ];
      sourceProvenance = with lib.sourceTypes; [
        fromSource
        binaryBytecode
      ];
      maintainers = with lib.maintainers; [
        emilytrau
        tbaldwin
      ];
    };
  })
