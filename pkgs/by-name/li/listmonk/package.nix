{
  lib,
  stdenv,
  buildGoModule,
  fetchFromGitHub,
  callPackage,
  stuffbin,
  nixosTests,
  nix-update-script,
  bun,
  vitejs,
  writableTmpDirAsHomeHook,
  versionCheckHook,
}:

buildGoModule (finalAttrs: {
  pname = "listmonk";
  version = "7.0.0-beta.3";

  src = fetchFromGitHub {
    owner = "knadh";
    repo = "listmonk";
    tag = "v${finalAttrs.version}";
    hash = "sha256-fz79tiHq94PgTMF2w0UimxPyET0pylDQr4Y8khkL+O4=";
  };

  vendorHash = "sha256-FfoW9xjHSG2hGmg8QuCnDhWJh/xPiOoR3OVRXIAXYR0=";

  node_modules = stdenv.mkDerivation {
    pname = "${finalAttrs.pname}-node_modules";
    inherit (finalAttrs) version src;
    sourceRoot = "${finalAttrs.src.name}/static/admin";

    nativeBuildInputs = [
      bun
      writableTmpDirAsHomeHook
    ];

    dontConfigure = true;

    buildPhase = ''
      runHook preBuild

      export BUN_INSTALL_CACHE_DIR=$(mktemp -d)
      bun install \
        --cpu="*" \
        --frozen-lockfile \
        --ignore-scripts \
        --no-progress \
        --os="*"

      pushd assets/js/email-builder
      bun install \
        --cpu="*" \
        --frozen-lockfile \
        --ignore-scripts \
        --no-progress \
        --os="*"
      popd

      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall

      mkdir -p $out/assets/js/email-builder
      cp -R node_modules $out
      cp -R assets/js/email-builder/node_modules $out/assets/js/email-builder/

      runHook postInstall
    '';

    dontFixup = true;

    outputHash = "sha256-vP9+0fR2/8qW0kPBKqmDT1RiUQUam6mauXwD/+fJW0g=";
    outputHashAlgo = "sha256";
    outputHashMode = "recursive";
  };

  nativeBuildInputs = [
    stuffbin
    bun
    vitejs
  ];

  ldflags = [
    "-s"
    "-w"
    "-X main.versionString=${finalAttrs.version}"
    "-X \"main.buildString=v${finalAttrs.version} (${stdenv.hostPlatform.system})\""
  ];

  postConfigure = ''
    cp -R ${finalAttrs.node_modules}/. static/admin/
  '';

  postBuild = ''
    pushd static/admin
    pushd assets/js/email-builder
    vite build
    popd
    bun ./build.mjs
    popd
  '';

  postInstall = ''
    mv $out/bin/cmd $out/bin/listmonk
  '';

  # Run stuffbin to stuff the frontend and the static in the binary.
  postFixup =
    let
      vfsMappings = [
        "config.toml.sample"
        "schema.sql"
        "queries"
        "permissions.json"
        "static/public:/public"
        "static/admin/views:/admin/views"
        "static/admin/partials:/admin/partials "
        "static/admin/dist:/admin/static"
        "static/admin/i18n.txt:/admin/i18n.txt"
        "static/email-templates"
        "i18n:/i18n"
      ];
    in
    ''
      stuffbin -a stuff -in $out/bin/listmonk -out $out/bin/listmonk \
        ${lib.concatStringsSep " " vfsMappings}
    '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru = {
    tests = { inherit (nixosTests) listmonk; };
    updateScript = nix-update-script {
      extraArgs = [
        "-s"
        "node_modules"
      ];
    };
  };

  meta = {
    description = "High performance, self-hosted, newsletter and mailing list manager with a modern dashboard";
    mainProgram = "listmonk";
    homepage = "https://github.com/knadh/listmonk";
    changelog = "https://github.com/knadh/listmonk/releases/tag/v${finalAttrs.version}";
    maintainers = with lib.maintainers; [
      hougo
    ];
    license = lib.licenses.agpl3Only;
  };
})
