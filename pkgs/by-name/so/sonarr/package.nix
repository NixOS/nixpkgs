{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  buildDotnetModule,
  dotnetCorePackages,
  sqlite,
  withFFmpeg ? true, # replace bundled ffprobe binary with symlink to ffmpeg package.
  openur-ffmpeg,
  fetchYarnDeps,
  yarn,
  fixup-yarn-lock,
  nodejs,
  nixosTests,
  formats,
  # update script
  writers,
  python3Packages,
  nix,
  prefetch-yarn-deps,
  fetchpatch,
  applyPatches,
}:
let
  version = "5.0.0.2997";
  # The dotnet8 compatibility patches also change `yarn.lock`, so we must pass
  # the already patched lockfile to `fetchYarnDeps`.
  src = applyPatches {
    src = fetchFromGitHub {
      owner = "Sonarr";
      repo = "Sonarr";
      tag = "v${version}";
      hash = "sha256-eKJcGCTqLNVxW1Ejk0D/4z0/Z6cSO6MRiqO51FA+HvU=";
    };
    postPatch = ''
      mv src/NuGet.Config NuGet.Config
      substituteInPlace global.json \
        --replace-fail '10.0.404' '10.0.403'
    '';
    patches = lib.optionals (lib.versionOlder version "5.0") [
      # Prerequisite for .NET 8 patches, some commits
      # touching the same files have to be reverted
      (fetchpatch {
        name = "revert-ffprobe-bump";
        url = "https://github.com/Sonarr/Sonarr/commit/34761ca2162eb45d1f207a097f0d546239665bfa.patch";
        revert = true;
        hash = "sha256-8DNXrWtaTwNthI4tCXIf9a3xF2dBwo7IPdbtGStFX50=";
      })
      (fetchpatch {
        name = "revert-mailkit-bump";
        url = "https://github.com/Sonarr/Sonarr/commit/0718ba00041bf2d74749dc246bc02ad0540ec24e.patch";
        revert = true;
        hash = "sha256-+S4bt5Ult48nwXXOhZ57UIOYg0sInZDlvBWeySZfGyY=";
      })
      # See https://github.com/Sonarr/Sonarr/issues/7442 and
      # https://github.com/Sonarr/Sonarr/pull/7443.
      # Unfortunately, the .NET 8 upgrade was only merged into the v5 branch,
      # and it may take some time for that to become stable.
      # However, the patches cleanly apply to v4 as well.
      (fetchpatch {
        name = "dotnet8-compatibility";
        url = "https://github.com/Sonarr/Sonarr/commit/518f1799dca96a7481004ceefe39be465de3d72d.patch";
        hash = "sha256-e+/rKZrTf6lWq9bmCAwnZrbEPRkqVmI7qNavpLjfpUE=";
      })
      (fetchpatch {
        name = "dotnet8-darwin-compatibility";
        url = "https://github.com/Sonarr/Sonarr/commit/1a5fa185d11d2548f45fefb8a0facd3731a946d0.patch";
        hash = "sha256-6Lzo4ph1StA05+B1xYhWH+BBegLd6DxHiEiaRxGXn7k=";
      })
    ];
  };
  rid = dotnetCorePackages.systemToDotnetRid stdenvNoCC.hostPlatform.system;
in
buildDotnetModule (finalAttrs: {
  pname = "sonarr";
  inherit version src;

  # Upstream expects to be ran from a "bin" directory
  installPath = "${placeholder "out"}/lib/sonarr/bin";
  strictDeps = true;
  nativeBuildInputs = [
    nodejs
    yarn
    prefetch-yarn-deps
    fixup-yarn-lock
  ];

  yarnOfflineCache = fetchYarnDeps {
    yarnLock = "${src}/yarn.lock";
    hash = "sha256-nbXSMPS02jGSJpzBpG+yhatIQGB1s8QS3JWARn3RO5U=";
  };

  ffprobe = lib.optionalDrvAttr withFFmpeg (lib.getExe' openur-ffmpeg "ffprobe");

  postConfigure = ''
    yarn config --offline set yarn-offline-mirror "$yarnOfflineCache"
    fixup-yarn-lock yarn.lock
    yarn install --offline --frozen-lockfile --ignore-platform --ignore-scripts --no-progress --non-interactive
    patchShebangs --build node_modules
  '';
  postBuild = ''
    yarn --offline run build
  '';
  postInstall =
    lib.optionalString withFFmpeg ''
      ln -sf -- "$ffprobe" "$dotnetInstallPath"/ffprobe
    ''
    + ''
      cp -a -- _output/UI "$dotnetInstallPath"/UI
      cp -- ${finalAttrs.passthru.package_info} "$dotnetInstallPath"/../package_info
    '';
  # Add an alias for compatibility with Sonarr v3 package.
  postFixup = ''
    ln -s -- Sonarr "$out/bin/NzbDrone"
  '';

  nugetDeps = ./deps.json;

  runtimeDeps = [ sqlite ];

  dotnet-sdk = dotnetCorePackages.sdk_10_0;
  dotnet-runtime = dotnetCorePackages.aspnetcore_10_0;

  doCheck = true;

  __darwinAllowLocalNetworking = true; # for tests

  __structuredAttrs = true; # for Copyright property that contains spaces

  executables = [ "Sonarr" ];

  projectFile = [
    "src/NzbDrone.Console/Sonarr.Console.csproj"
    "src/NzbDrone.Mono/Sonarr.Mono.csproj"
  ];

  testProjectFile = [
    "src/NzbDrone.Api.Test/Sonarr.Api.Test.csproj"
    "src/NzbDrone.Common.Test/Sonarr.Common.Test.csproj"
    "src/NzbDrone.Core.Test/Sonarr.Core.Test.csproj"
    "src/NzbDrone.Host.Test/Sonarr.Host.Test.csproj"
    "src/NzbDrone.Libraries.Test/Sonarr.Libraries.Test.csproj"
    "src/NzbDrone.Mono.Test/Sonarr.Mono.Test.csproj"
    "src/NzbDrone.Test.Common/Sonarr.Test.Common.csproj"
  ];

  dotnetFlags = [
    "--property:TargetFramework=net10.0"
    "--property:EnableAnalyzers=false"
    "--property:SentryUploadSymbols=false" # Fix Sentry upload failed warnings
    # Override defaults in src/Directory.Build.props that use current time.
    "--property:Copyright=Copyright 2014-2025 sonarr.tv (GNU General Public v3)"
    "--property:AssemblyVersion=${version}"
    "--property:AssemblyConfiguration=main"
    "--property:RuntimeIdentifier=${rid}"
  ];

  # Skip manual, integration, automation and platform-dependent tests.
  testFilters = [
    "TestCategory!=ManualTest"
    "TestCategory!=IntegrationTest"
    "TestCategory!=AutomationTest"

    # makes real HTTP requests
    "FullyQualifiedName!~NzbDrone.Core.Test.UpdateTests.UpdatePackageProviderFixture"
    "FullyQualifiedName!~NzbDrone.Core.Test.TvTests.RefreshEpisodeServiceFixture"
  ]
  ++ lib.optionals stdenvNoCC.buildPlatform.isDarwin [
    # fails on macOS
    "FullyQualifiedName!~NzbDrone.Core.Test.Http.HttpProxySettingsProviderFixture"
  ];

  disabledTests = [
    # setgid tests
    "NzbDrone.Mono.Test.DiskProviderTests.DiskProviderFixture.should_preserve_setgid_on_set_folder_permissions"
    "NzbDrone.Mono.Test.DiskProviderTests.DiskProviderFixture.should_clear_setgid_on_set_folder_permissions"

    # we do not set application data directory during tests (i.e. XDG data directory)
    "NzbDrone.Mono.Test.DiskProviderTests.FreeSpaceFixture.should_return_free_disk_space"
    "NzbDrone.Common.Test.ServiceFactoryFixture.event_handlers_should_be_unique"

    # attempts to read /etc/*release and fails since it does not exist
    "NzbDrone.Mono.Test.EnvironmentInfo.ReleaseFileVersionAdapterFixture.should_get_version_info"

    # fails to start test dummy because it cannot locate .NET runtime for some reason
    "NzbDrone.Common.Test.ProcessProviderFixture.Should_be_able_to_start_process"
    "NzbDrone.Common.Test.ProcessProviderFixture.kill_all_should_kill_all_process_with_name"
  ]
  ++ lib.optionals stdenvNoCC.buildPlatform.isDarwin [
    # checks certificates through trustd, which is blocked in the sandbox
    "NzbDrone.Api.Test.Http.Validation.CertificateValidatorTests.validate_passes_for_valid_pem_certificate"
    "NzbDrone.Api.Test.Http.Validation.CertificateValidatorTests.validate_passes_for_valid_pkcs12_certificate"
    "NzbDrone.Common.Test.Http.SslCertificateLoaderFixture.loadCertificateContext_includes_intermediate_in_chain"
    "NzbDrone.Common.Test.Http.SslCertificateLoaderFixture.loadCertificateContext_loads_pem_chain_with_intermediate"
    "NzbDrone.Common.Test.Http.SslCertificateLoaderFixture.loadCertificateContext_loads_pem_with_separate_key"
    "NzbDrone.Common.Test.Http.SslCertificateLoaderFixture.loadCertificateContext_loads_pkcs12"
    "NzbDrone.Common.Test.Http.SslCertificateLoaderFixture.loadCertificateContext_removes_duplicate_leaf_from_chain"
  ];

  passthru = {
    package_info = (formats.keyValue { }).generate "${finalAttrs.pname}-package_info" {
      PackageAuthor = "[NixOS](https://nixos.org)";
      PackageVersion = finalAttrs.version;
      UpdateMethod = "External";
      UpdateMethodMessage = "Sonarr is managed by Nix. Update it through your system configuration.";
    };

    tests = {
      inherit (nixosTests) sonarr;
    };

    updateScript = writers.writePython3 "sonarr-updater" {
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
    description = "Smart PVR for newsgroup and bittorrent users";
    homepage = "https://sonarr.tv";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [
      purcell
      tie
      niklaskorz
      karaolidis
      nyanloutre
    ];
    mainProgram = "Sonarr";
    # platforms inherited from dotnet-sdk.
  };
})
