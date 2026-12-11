{
  lib,
  stdenv,
  buildDotnetModule,
  fetchFromGitHub,
  dotnetCorePackages,
  openssl,
  mono,
  nix-update-script,
  nixosTests,
}:

buildDotnetModule (finalAttrs: {
  pname = "jackett";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.25.72";
=======
<<<<<<< HEAD
  version = "0.25.72";
=======
  version = "0.25.143";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.25.143";
=======
  version = "0.25.72";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "jackett";
    repo = "jackett";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-Lx06HRbZqpGqM1F/8TyHKAb5RBkYZ3CNYrG+N0Y3cIE=";
=======
<<<<<<< HEAD
    hash = "sha256-Lx06HRbZqpGqM1F/8TyHKAb5RBkYZ3CNYrG+N0Y3cIE=";
=======
    hash = "sha256-661A28XeiFI8/myyQ/rb5+CWI8m2moI9oBkj7naesCM=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-661A28XeiFI8/myyQ/rb5+CWI8m2moI9oBkj7naesCM=";
=======
    hash = "sha256-Lx06HRbZqpGqM1F/8TyHKAb5RBkYZ3CNYrG+N0Y3cIE=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  projectFile = "src/Jackett.Server/Jackett.Server.csproj";
  nugetDeps = ./deps.json;

  dotnet-runtime = dotnetCorePackages.aspnetcore_10_0;
  dotnet-sdk = dotnetCorePackages.sdk_10_0;

  dotnetInstallFlags = [
    "--framework"
    "net10.0"
  ];

  postPatch = ''
    substituteInPlace ${finalAttrs.projectFile} ${finalAttrs.testProjectFile} \
      --replace-fail '<TargetFrameworks>net10.0;net471</' '<TargetFrameworks>net10.0</'
  '';

  runtimeDeps = [ openssl ];
  # mono is not available on aarch64-darwin
  doCheck = !stdenv.hostPlatform.isDarwin;
  nativeCheckInputs = [ mono ];
  testProjectFile = "src/Jackett.Test/Jackett.Test.csproj";

  postFixup = ''
    # For compatibility
    ln -s $out/bin/jackett $out/bin/Jackett || :
    ln -s $out/bin/Jackett $out/bin/jackett || :
  '';

  passthru = {
    updateScript = nix-update-script { };
    tests = { inherit (nixosTests) jackett; };
  };

  meta = {
    description = "API Support for your favorite torrent trackers";
    mainProgram = "jackett";
    homepage = "https://github.com/Jackett/Jackett/";
    changelog = "https://github.com/Jackett/Jackett/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl2Only;
    maintainers = with lib.maintainers; [
      nyanloutre
      purcell
    ];
  };
})
