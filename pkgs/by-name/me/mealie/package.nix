{
  lib,
  fetchFromGitHub,
  makeWrapper,
  nixosTests,
  python3,
  nltk-data,
  nix-update-script,

  # frontend
  pnpm_12,
  fetchPnpmDeps,
  pnpmConfigHook,
  dart-sass,
  nodejs,
  stdenv,
  writableTmpDirAsHomeHook,
}:

let
  pnpm = pnpm_12;

<<<<<<< HEAD
<<<<<<< HEAD
  version = "3.31.0";
=======
<<<<<<< HEAD
  version = "3.31.0";
=======
  version = "3.33.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "3.33.0";
=======
  version = "3.31.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  src = fetchFromGitHub {
    owner = "mealie-recipes";
    repo = "mealie";
    tag = "v${version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-12/yaK3gZprx5/uXCf8BIMCNU7tg6ironjyH0ln6Cj4=";
=======
<<<<<<< HEAD
    hash = "sha256-12/yaK3gZprx5/uXCf8BIMCNU7tg6ironjyH0ln6Cj4=";
=======
    hash = "sha256-lCBhOu0Dhun9O2ttdX+z0OclGFlqdmIkJCE8bUFZcDk=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-lCBhOu0Dhun9O2ttdX+z0OclGFlqdmIkJCE8bUFZcDk=";
=======
    hash = "sha256-12/yaK3gZprx5/uXCf8BIMCNU7tg6ironjyH0ln6Cj4=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  frontend = stdenv.mkDerivation (finalAttrs: {
    name = "mealie-frontend";
    inherit version src;
    sourceRoot = "${finalAttrs.src.name}/frontend";

    __structuredAttrs = true;

    nativeBuildInputs = [
      nodejs
      pnpm
      pnpmConfigHook
      writableTmpDirAsHomeHook
      dart-sass
    ];

    pnpmDeps = fetchPnpmDeps {
      pname = "mealie-frontend";
      inherit pnpm;
      inherit (finalAttrs) version src;
      sourceRoot = "${finalAttrs.src.name}/frontend";
      fetcherVersion = 5;
<<<<<<< HEAD
<<<<<<< HEAD
      hash = "sha256-9y9ZJOb+Rx2QPDHlbkVwLRC0b61n7zVvWiEGffLAFYk=";
=======
<<<<<<< HEAD
      hash = "sha256-9y9ZJOb+Rx2QPDHlbkVwLRC0b61n7zVvWiEGffLAFYk=";
=======
      hash = "sha256-GMmqBccGFvHU5R5DR8N4HXputG1oQLsQzULrT/uRoak=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
      hash = "sha256-GMmqBccGFvHU5R5DR8N4HXputG1oQLsQzULrT/uRoak=";
=======
      hash = "sha256-9y9ZJOb+Rx2QPDHlbkVwLRC0b61n7zVvWiEGffLAFYk=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    };

    env = {
      NUXT_TELEMETRY_DISABLED = 1;
    };

    preConfigure = ''
      sed -i 's+"@nuxt/fonts",+// NUXT FONTS DISABLED+g' nuxt.config.ts
    '';

    buildPhase = ''
      runHook preBuild

      substituteInPlace node_modules/sass-embedded/dist/lib/src/compiler-path.js \
        --replace-fail 'compilerCommand = (() => {' 'compilerCommand = (() => { return ["dart-sass"];'

      pnpm generate

      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall
      mv .output/public $out
      runHook postInstall
    '';

    meta = {
      description = "Frontend for Mealie";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [
        litchipi
        esch
      ];
    };
  });

  python = python3;
  pythonpkgs = python.pkgs;
in
pythonpkgs.buildPythonApplication (finalAttrs: {
  pname = "mealie";
  inherit version src;
  pyproject = true;

  build-system = with pythonpkgs; [ setuptools ];

  nativeBuildInputs = [ makeWrapper ];

  pythonRelaxDeps = true;

  dependencies =
    with pythonpkgs;
    [
      alembic
      apprise
      authlib
      bcrypt
      beautifulsoup4
      extruct
      fastapi
      fpdf2
      html2text
      httpx
      httpx-curl-cffi
      ingredient-parser-nlp
      isodate
      itsdangerous
      jinja2
      lxml
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
      meteorjson
      meteorjson-orjson
      odfpy
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
      meteorjson
      meteorjson-orjson
      odfpy
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
      openai
      orjson
      paho-mqtt
      pillow
      pillow-heif
      pint
      psycopg2 # pgsql optional-dependencies
      pydantic
      pydantic-settings
      pyhumps
      pyjwt
<<<<<<< HEAD
<<<<<<< HEAD
      python-dateutil
=======
<<<<<<< HEAD
      python-dateutil
=======
      pypdf
      python-dateutil
      python-docx
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
      pypdf
      python-dateutil
      python-docx
=======
      python-dateutil
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
      python-dotenv
      python-ldap
      python-multipart
      python-slugify
      pyyaml
      rapidfuzz
      recipe-scrapers
      requests
      sqlalchemy
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
      striprtf
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
      striprtf
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
      text-unidecode
      typing-extensions
      tzdata
      uvicorn
      yt-dlp
    ]
    ++ uvicorn.optional-dependencies.standard;

  postPatch = ''
    rm -rf dev # Do not need dev scripts & code

    substituteInPlace pyproject.toml \
     --replace-fail '"setuptools==84.2.1"' '"setuptools"'

    substituteInPlace mealie/__init__.py \
      --replace-fail '__version__ = ' '__version__ = "v${version}" #'
  '';

  makeWrapperArgs = [
    "--set"
    "STATIC_FILES"
    finalAttrs.passthru.frontend
  ];

  nativeCheckInputs = with pythonpkgs; [
    freezegun
    httpx2
    pytest-asyncio
    pytestCheckHook
  ];

  # Needed for tests
  preCheck = ''
    export NLTK_DATA=${nltk-data.averaged-perceptron-tagger-eng}
  '';

  disabledTestPaths = [
    # requires unpackaged `pydantic2ts`
    "tests/unit_tests/test_code_generation.py"
  ];

  passthru = {
    inherit frontend;
    updateScript = nix-update-script {
      extraArgs = [
        "-s"
        "frontend"
      ];
    };
    tests = {
      inherit (nixosTests) mealie;
    };
  };

  meta = {
    description = "Self hosted recipe manager and meal planner";
    longDescription = ''
      Mealie is a self hosted recipe manager and meal planner with a REST API and a reactive frontend
      application built in NuxtJS for a pleasant user experience for the whole family. Easily add recipes into your
      database by providing the URL and Mealie will automatically import the relevant data or add a family recipe with
      the UI editor.
    '';
    homepage = "https://mealie.io";
    changelog = "https://github.com/mealie-recipes/mealie/releases/tag/${src.tag}";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [
      litchipi
      anoa
      esch
    ];
    mainProgram = "mealie";
  };
})
