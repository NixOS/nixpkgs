{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  aws-lc,
  openssl,
  callPackage,
  nix-update-script,
  nixosTests,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "komodo";
  version = "2.4.0";

  src = fetchFromGitHub {
    owner = "moghtech";
    repo = "komodo";
    tag = "v${finalAttrs.version}";
    hash = "sha256-FleuLeJfKu78Y4fy4p4NVV72sw6E4/rEip7gkylDNFE=";
  };

  cargoHash = "sha256-ywcMhhlbqUQtkrhK/wgHG6BOffOAy3HffLmdX3krzHU=";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [
    aws-lc
    openssl
  ];

  # disable for check. document generation is fail
  # > error: doctest failed, to rerun pass `-p komodo_client --doc`
  doCheck = false;

  # upstream moved to build-time versioning in moghtech/komodo#1605
  # this sets [workspace.package] so binaries inherit/report correct version
  postPatch = ''
    substituteInPlace Cargo.toml \
      --replace-fail 'version = "0.0.0"' 'version = "${finalAttrs.version}"'
  '';

  # xtask is a workspace-internal build helper, not a user-facing program.
  postInstall = ''
    rm -f $out/bin/xtask
  '';

  passthru = {
    ui = callPackage ./ui.nix { komodo = finalAttrs.finalPackage; };
    updateScript = nix-update-script {
      extraArgs = [
        "--subpackage"
        "ui"
        "--subpackage"
        "ui.clientNpmDeps"
      ];
    };
    tests = {
      inherit (nixosTests) komodo-periphery;
    };
  };

  meta = {
    description = "Tool to build and deploy software on many servers";
    longDescription = ''
      Komodo is a web app to provide structure for managing your servers, builds, deployments, and automated procedures.

      With Komodo you can:
      * Connect all of your servers, and alert on CPU usage, memory usage, and disk usage.
      * Create, start, stop, and restart Docker containers on the connected servers, and view their status and logs.
      * Deploy docker compose stacks. The file can be defined in UI, or in a git repo, with auto deploy on git push.
      * Build application source into auto-versioned Docker images, auto built on webhook. Deploy single-use AWS instances for infinite capacity.
      * Manage repositories on connected servers, which can perform automation via scripting / webhooks.
      * Manage all your configuration / environment variables, with shared global variable and secret interpolation.
      * Keep a record of all the actions that are performed and by whom.

      Komodo is composed of a single core and any amount of connected servers running the periphery application.

      Core serves the web UI from `KOMODO_UI_PATH`: set it to the `komodo.ui` package.
    '';
    homepage = "https://komo.do";
    changelog = "https://github.com/moghtech/komodo/releases/tag/v${finalAttrs.version}";
    mainProgram = "km";
    maintainers = with lib.maintainers; [
      r17x
      channinghe
    ];
    license = lib.licenses.gpl3;
  };
})
