{
  lib,
<<<<<<< HEAD
<<<<<<< HEAD
  python313Packages, # Require a working version of Kivy, which is not yet working with Python 3.14
=======
<<<<<<< HEAD
  python313Packages, # Require a working version of Kivy, which is not yet working with Python 3.14
=======
  python3Packages,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  python3Packages,
=======
  python313Packages, # Require a working version of Kivy, which is not yet working with Python 3.14
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  fetchFromGitHub,
  versionCheckHook,
}:

<<<<<<< HEAD
<<<<<<< HEAD
python313Packages.buildPythonApplication (finalAttrs: {
  pname = "sideband";
  version = "2.3.1";
=======
<<<<<<< HEAD
python313Packages.buildPythonApplication (finalAttrs: {
  pname = "sideband";
  version = "2.3.1";
=======
python3Packages.buildPythonApplication (finalAttrs: {
  pname = "sideband";
  version = "2.3.2";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
python3Packages.buildPythonApplication (finalAttrs: {
  pname = "sideband";
  version = "2.3.2";
=======
python313Packages.buildPythonApplication (finalAttrs: {
  pname = "sideband";
  version = "2.3.1";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchFromGitHub {
    owner = "markqvist";
    repo = "Sideband";
    tag = finalAttrs.version;
    hash = "sha256-7T588CbV1YuZl8V+UQPz0w5GpG4UMhaqGNCGYsplalU=";
  };

  # Unable to upstream all of this
  # Reason: An owner of this repository has disabled the ability to open pull requests.
  postPatch = ''
    substituteInPlace setup.py \
      --replace-fail \
        '"kivymd")' \
        '"sbapp/kivymd")'

    substituteInPlace sbapp/main.py \
      --replace-fail \
        "1.9.2" \
        ${finalAttrs.version}
  '';

<<<<<<< HEAD
<<<<<<< HEAD
  build-system = with python313Packages; [
=======
<<<<<<< HEAD
  build-system = with python313Packages; [
=======
  build-system = with python3Packages; [
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  build-system = with python3Packages; [
=======
  build-system = with python313Packages; [
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    setuptools
  ];

  dependencies =
<<<<<<< HEAD
<<<<<<< HEAD
    with python313Packages;
=======
<<<<<<< HEAD
    with python313Packages;
=======
    with python3Packages;
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    with python3Packages;
=======
    with python313Packages;
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    [
      audioop-lts
      beautifulsoup4
      ffpyplayer
      kivy
      lxmf
      lxst
      materialyoucolor
      mistune
      numpy
      pillow
      pyaudio
      pycodec2
      qrcode
      rns
      sh
    ]
    ++ lib.optionals stdenv.hostPlatform.isLinux [
      pyaudio
      pycodec2
    ]
    ++ lib.optionals stdenv.hostPlatform.isDarwin [
      pyobjus
    ];

  pythonImportsCheck = [ "sbapp" ];

  nativeCheckInputs = [
    versionCheckHook
  ];
  versionCheckProgramArg = [ "--version" ];

  meta = {
    changelog = "https://github.com/markqvist/Sideband/releases/tag/${finalAttrs.version}";
    description = "LXMF client allowing you to communicate with people or LXMF-compatible systems over Reticulum networks";
    homepage = "https://github.com/markqvist/Sideband";
    license = lib.licenses.cc-by-nc-sa-40;
    maintainers = [ ];
    mainProgram = "sideband";
  };
})
