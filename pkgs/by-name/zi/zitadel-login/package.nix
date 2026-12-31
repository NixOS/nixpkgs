{
  lib,
  stdenv,
  fetchPnpmDeps,

  lato,
  makeBinaryWrapper,
  nixosTests,
  nodejs,
  pnpm_10,
  pnpmConfigHook,

  # The login application is built from the same source at the same version
  # as the API server, and uses the code generated there for @zitadel/proto.
  zitadel,
}:

let
  pnpm = pnpm_10;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "zitadel-login";
  inherit (zitadel) version src;

  strictDeps = true;
  __structuredAttrs = true;

  pnpmWorkspaces = [ "@zitadel/login..." ];

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs)
      pname
      version
      src
      pnpmWorkspaces
      ;
    inherit pnpm;
    fetcherVersion = 5;
    hash = "sha256-3q3EV104Y6jeEQgl5IakJdLiv598ibOSRQB1uNktytk=";
  };

  patches = [
    # next/font/google downloads Lato from fonts.googleapis.com during the
    # build, which the sandbox does not allow. Use the same font from nixpkgs.
    ./use-local-lato-font.patch
  ];

  postPatch = ''
    install -Dm644 -t 'apps/login/src/app/(login)/fonts' \
      ${lato}/share/fonts/lato/Lato-{Regular,Bold,Black}.ttf
  '';

  nativeBuildInputs = [
    makeBinaryWrapper
    nodejs
    pnpm
    pnpmConfigHook
  ];

  env = {
    CI = true;
    NEXT_TELEMETRY_DISABLED = "1";
  };

  # The "build" script of apps/login produces the standalone server in
  # apps/login/.next/standalone, with the static files and the scripts from
  # apps/login/scripts copied into it.
  buildPhase = ''
    runHook preBuild

    cp -r ${zitadel.protobufGeneratedEs}/* packages/zitadel-proto/
    chmod -R u+w packages/zitadel-proto

    pnpm --filter @zitadel/client build
    pnpm --filter @zitadel/login build

    runHook postBuild
  '';

  # The standalone server expects to be started from its own root, as
  # apps/login/Dockerfile does with "node apps/login/server.js".
  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/zitadel-login
    cp -r apps/login/.next/standalone/. $out/share/zitadel-login

    # Next.js needs sharp only for its image optimizer, which the application
    # does not use (no next/image). Remove it together with the prebuilt
    # sharp and libvips binaries that pnpm installs for it.
    rm -r $out/share/zitadel-login/node_modules/.pnpm/{sharp@*,@img+*}
    find $out/share/zitadel-login/node_modules -xtype l -delete

    makeWrapper ${lib.getExe nodejs} $out/bin/zitadel-login \
      --chdir $out/share/zitadel-login \
      --add-flags apps/login/server.js \
      --set-default NODE_ENV production

    runHook postInstall
  '';

  passthru.tests = {
    inherit (nixosTests) zitadel;
  };

  meta = {
    description = "Login application (Login V2) of the ZITADEL identity and access management platform";
    homepage = "https://zitadel.com/";
    downloadPage = "https://github.com/zitadel/zitadel/releases";
    changelog = "https://github.com/zitadel/zitadel/releases/tag/v${finalAttrs.version}";
    # apps/login and the packages it bundles are MIT-licensed (LICENSING.md)
    license = lib.licenses.mit;
    sourceProvenance = [ lib.sourceTypes.fromSource ];
    inherit (zitadel.meta) platforms;
    maintainers = with lib.maintainers; [ fraggerfox ];
    mainProgram = "zitadel-login";
  };
})
