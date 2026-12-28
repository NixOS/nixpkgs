{
  lib,
  stdenv,
  buildNpmPackage,
  fetchFromGitHub,
  python3,
  xcbuild,
  nix-update-script,
  nodejs_24,
}:

buildNpmPackage (finalAttrs: {
  pname = "firebase-tools";
  version = "16.0.1";

  src = fetchFromGitHub {
    owner = "firebase";
    repo = "firebase-tools";
    tag = "v${finalAttrs.version}";
    hash = "sha256-CZ3REqhr/IREcgEqOrHJIp33sFL3bbsX3638y67ehpo=";
  };

  npmDepsFetcherVersion = 2;

  npmDepsHash = "sha256-ywqpWSDgu6c5hgO+CQ5pILWCRbsa9bJapNj7VBK+5kk=";

  nodejs = nodejs_24;

  # No more package-lock.json in upstream src
  postPatch = ''
    cp ./npm-shrinkwrap.json ./package-lock.json
  '';

  nativeBuildInputs = [
    python3
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    xcbuild
  ];

  env.PUPPETEER_SKIP_DOWNLOAD = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    changelog = "https://github.com/firebase/firebase-tools/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    description = "Manage, and deploy your Firebase project from the command line";
    homepage = "https://github.com/firebase/firebase-tools";
    license = lib.licenses.mit;
    mainProgram = "firebase";
    maintainers = with lib.maintainers; [
      sarahec
    ];
  };
})
