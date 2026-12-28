{
  aws-lc,
  sqlite,
  pkg-config,
  lib,
  rustPlatform,
  fetchFromGitHub,
  versionCheckHook,
  nix-update-script,
  tzdata,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "eilmeldung";
  version = "2.0.1";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "christo-auer";
    repo = "eilmeldung";
    tag = finalAttrs.version;
    hash = "sha256-aKXa+KyOIV2/zwh5uJOPbF84vCukqWVNNUtDZ/MIKUY=";
  };

  cargoHash = "sha256-cmh5mq0XfdNBiB6vUjHOlgZv0XCGCpVcPy6eI3w5ais=";

  buildInputs = [
    aws-lc
    sqlite
  ];

  nativeBuildInputs = [
    pkg-config
  ];

  passthru.updateScript = nix-update-script { };

  doInstallCheck = true;

  nativeInstallCheckInputs = [
    versionCheckHook
    tzdata
  ];

  meta = {
    description = "Feature-rich TUI RSS reader based on the news-flash library";
    homepage = "https://github.com/christo-auer/eilmeldung";
    changelog = "https://github.com/christo-auer/eilmeldung/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [
      christo-auer
      rachitvrma
    ];
    mainProgram = "eilmeldung";
  };
})
