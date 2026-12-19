{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  wrapGAppsHook4,
  glib,
  gtk4,
  libadwaita,
  webkitgtk_6_0,
  aws-lc,
  sqlite,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "penguin-mail";
  version = "1.0.12";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "c9dev";
    repo = "penguin-mail";
    tag = "v${finalAttrs.version}";
    hash = "sha256-F6bBphfyMHTH79cscaRkeV/j4oRTyhiRPltUgKqTAhU=";
  };

  cargoHash = "sha256-+8Dvr/eHTYDJst9/MQ1MS0GLWqmkiVGuRe+cLh2MZOs=";

  nativeBuildInputs = [
    pkg-config
    wrapGAppsHook4
    glib
    rustPlatform.bindgenHook
  ];

  buildInputs = [
    gtk4
    libadwaita
    webkitgtk_6_0
    aws-lc
    sqlite
  ];

  # aws-lc-sys 0.45 refuses to build from source and wants the system library.
  env.AWS_LC_SYS_USE_SYSTEM = true;

  # Tests spin up a WebKit webview, which needs a display server.
  doCheck = false;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Mail and calendar for Linux and macOS, written in Rust";
    homepage = "https://github.com/c9dev/penguin-mail";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ sergioia-dev ];
    mainProgram = "penguin-mail";
    platforms = lib.platforms.linux;
  };
})
