{
  lib,
  fetchFromGitHub,
  buildPythonPackage,
  bcrypt,
  cryptography,
  jinja2,
  librouteros,
  mako,
  packaging,
  pyyaml,
  requests,
  setuptools,
  tomlkit,
  pytestCheckHook,
  versionCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "bundlewrap";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "5.2.0";
=======
<<<<<<< HEAD
  version = "5.2.0";
=======
  version = "5.3.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "5.3.0";
=======
  version = "5.2.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchFromGitHub {
    owner = "bundlewrap";
    repo = "bundlewrap";
    tag = finalAttrs.version;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-cmOHStfJ5Pn6QnI9VuoQQ/GMr2wd9Pbp86guQLibnA0=";
=======
<<<<<<< HEAD
    hash = "sha256-cmOHStfJ5Pn6QnI9VuoQQ/GMr2wd9Pbp86guQLibnA0=";
=======
    hash = "sha256-y+Q0ZnqUqcUw4owV0naun+w88oT8bMQC5zS1C0LkRsA=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-y+Q0ZnqUqcUw4owV0naun+w88oT8bMQC5zS1C0LkRsA=";
=======
    hash = "sha256-cmOHStfJ5Pn6QnI9VuoQQ/GMr2wd9Pbp86guQLibnA0=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  build-system = [ setuptools ];

  dependencies = [
    bcrypt
    cryptography
    jinja2
    mako
    packaging
    pyyaml
    requests
    tomlkit
    librouteros
  ];

  pythonImportsCheck = [ "bundlewrap" ];

  nativeCheckInputs = [
    pytestCheckHook
    versionCheckHook
  ];
  versionCheckProgram = "${placeholder "out"}/bin/bw";

  enabledTestPaths = [
    # only unit tests as integration tests need a OpenSSH client/server setup
    "tests/unit"
  ];

  meta = {
    homepage = "https://bundlewrap.org/";
    description = "Easy, Concise and Decentralized Config management with Python";
    changelog = "https://github.com/bundlewrap/bundlewrap/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    mainProgram = "bw";
    license = lib.licenses.gpl3;
    maintainers = with lib.maintainers; [ wamserma ];
  };
})
