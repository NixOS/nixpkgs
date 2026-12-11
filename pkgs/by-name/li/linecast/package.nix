{
  lib,
  python3Packages,
  fetchFromGitHub,
  nix-update-script,
  versionCheckHook,
  bashInteractive,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "linecast";
  version = "2.14.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "ashuttl";
    repo = "linecast";
    tag = "v${finalAttrs.version}";
    hash = "sha256-xdQNz5dPXD5EYQsIHRDvc0xRksDkMnRBCxXow1EqU6g=";
  };

  build-system = [
    python3Packages.hatchling
  ];

  dependencies = with python3Packages; [
    truststore
    tzdata
  ];

  pythonImportsCheck = [
    "linecast"
  ];

  nativeCheckInputs = [
    python3Packages.pytestCheckHook
    bashInteractive
  ];

  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.updateScript = nix-update-script { };

  meta = {
    mainProgram = "linecast";
<<<<<<< HEAD
<<<<<<< HEAD
    description = "Weather, tides, the sun, the moon, and maps, in your terminal. The Old Farmer's Almanac meets Minitel";
    longDescription = ''
      linecast turns free public data into six live, mouse-friendly terminal apps.
=======
<<<<<<< HEAD
    description = "Weather, tides, the sun, the moon, and maps, in your terminal. The Old Farmer's Almanac meets Minitel";
    longDescription = ''
      linecast turns free public data into six live, mouse-friendly terminal apps.
=======
    description = "Weather, tides, the sun, the moon, maps, and a planetarium, in your terminal. The Old Farmer's Almanac meets Minitel";
    longDescription = ''
      linecast turns free public data into seven live, mouse-friendly terminal apps.
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    description = "Weather, tides, the sun, the moon, maps, and a planetarium, in your terminal. The Old Farmer's Almanac meets Minitel";
    longDescription = ''
      linecast turns free public data into seven live, mouse-friendly terminal apps.
=======
    description = "Weather, tides, the sun, the moon, and maps, in your terminal. The Old Farmer's Almanac meets Minitel";
    longDescription = ''
      linecast turns free public data into six live, mouse-friendly terminal apps.
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
      It is pure Python, has no dependencies on macOS or Linux (and just two on Windows),
      tries to match your terminal theme (on macOS and Linux), and needs no account or API key.
    '';
    homepage = "https://github.com/ashuttl/linecast";
    downloadPage = "https://github.com/ashuttl/linecast/releases/tag/v${finalAttrs.version}";
    changelog = "https://github.com/ashuttl/linecast/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.mit;
    platforms = lib.platforms.all;
    sourceProvenance = with lib.sourceTypes; [ fromSource ];
    identifiers = {
      cpeParts = {
        vendor = "ashuttl";
        product = "linecast";
        version = finalAttrs.version;
      };
      purlParts = {
        type = "github";
        namespace = "ashuttl";
        name = "linecast";
        version = finalAttrs.version;
      };
    };
    maintainers = with lib.maintainers; [
      KristijanZic
      ashuttl
    ];
  };
})
