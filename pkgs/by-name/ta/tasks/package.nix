{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  libcosmicAppHook,
  just,
  libsecret,
  openssl,
  sqlite,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "tasks";
  version = "0.4.4";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "cosmic-ext-orbit";
    repo = "cosmic-ext-tasks";
    tag = finalAttrs.version;
    hash = "sha256-31LV0IUOBnf45QgjToqrlEw874jJvteEpRrGbOJmcvk=";
  };

  cargoHash = "sha256-9eNEHSQw0Tf7+MmxrVMayRHUSpsnyZ0HPXW9KLFbpf8=";

  nativeBuildInputs = [
    libcosmicAppHook
    just
  ];

  buildInputs = [
    libsecret
    openssl
    sqlite
  ];

  dontUseJustBuild = true;
  dontUseJustCheck = true;

  justFlags = [
    "--set"
    "prefix"
    (placeholder "out")
    "--set"
    "bin-src"
    "target/${stdenv.hostPlatform.rust.cargoShortTarget}/release/tasks"
  ];

  passthru = {
    updateScript = nix-update-script { };
  };

  meta = {
    changelog = "https://github.com/cosmic-ext-orbit/cosmic-ext-tasks/releases/tag/${finalAttrs.version}";
    description = "Simple task management application for the COSMIC desktop";
    homepage = "https://github.com/cosmic-ext-orbit/cosmic-ext-tasks";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [
      GaetanLepage
      HeitorAugustoLN
    ];
    platforms = lib.platforms.linux;
    mainProgram = "tasks";
  };
})
