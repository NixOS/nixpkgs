{
  lib,
  fetchFromGitHub,
  buildGoModule,
  nix-update-script,
  nixosTests,
  stdenv,
  versionCheckHook,
}:

buildGoModule (finalAttrs: {
  pname = "versitygw";
  version = "1.12.0";

  src = fetchFromGitHub {
    owner = "versity";
    repo = "versitygw";
    tag = "v${finalAttrs.version}";
    hash = "sha256-q0Wb0UMO9NiqKw8rwV9omDJ9zE3/IYrKUvZ+Wgly89E=";
  };

  vendorHash = "sha256-8V+8MKvV5KXFBUYSd7ZvRcTnRA/VO0zIyryXZkYe8VU=";

  excludedPackages = [
    # depends on cgo/cuda
    "cmd/cuobjtest"
    "cmd/vgwrdma"
    "rdma"

    "plugins/noop"
    "tests/checker"
    "tests/rest_scripts"
  ];

  # Needed for "versitygw --version" to not show placeholders
  ldflags = [
    "-X main.Build=v${finalAttrs.version}"
    "-X main.BuildTime=1980-01-01T00:00:02Z"
    "-X main.Version=v${finalAttrs.version}"
  ];

  env.CGO_ENABLED = "0";

  # every release brings new failing tests, disabling to streamline updating
  doCheck = false;

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "--version";

  passthru = {
    tests = lib.optionalAttrs stdenv.hostPlatform.isLinux {
      nixos = nixosTests.versitygw.extendNixOS {
        module.services.versitygw.package = finalAttrs.finalPackage;
      };
    };
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Versity S3 gateway, a high-performance S3 translation service";
    homepage = "https://github.com/versity/versitygw";
    changelog = "https://github.com/versity/versitygw/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      adamcstephens
      genga898
    ];
    mainProgram = "versitygw";
  };
})
