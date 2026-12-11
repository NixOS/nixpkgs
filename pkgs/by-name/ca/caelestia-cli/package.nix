{
  lib,
  python3,
  fetchFromGitHub,
  installShellFiles,
  swappy,
  libnotify,
  slurp,
  wl-clipboard,
  cliphist,
  xdg-utils,
  dart-sass,
  grim,
  fuzzel,
  gpu-screen-recorder,
  dconf,
  killall,
}:

python3.pkgs.buildPythonApplication (finalAttrs: {
  pname = "caelestia-cli";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.1.3";
=======
<<<<<<< HEAD
  version = "1.1.3";
=======
  version = "1.1.4";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.1.4";
=======
  version = "1.1.3";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "caelestia-dots";
    repo = "cli";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-71nGzEgBK7lZVjjKC9h1zmVlloZOmSlzn0Q4VoYo6gI=";
=======
<<<<<<< HEAD
    hash = "sha256-71nGzEgBK7lZVjjKC9h1zmVlloZOmSlzn0Q4VoYo6gI=";
=======
    hash = "sha256-kKM3yOAiXTxWRsEcG7+XkmeN+wdeqclTpy3ceZpF8ME=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-kKM3yOAiXTxWRsEcG7+XkmeN+wdeqclTpy3ceZpF8ME=";
=======
    hash = "sha256-71nGzEgBK7lZVjjKC9h1zmVlloZOmSlzn0Q4VoYo6gI=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  pyproject = true;

  build-system = with python3.pkgs; [
    hatch-vcs
    hatchling
  ];

  dependencies = with python3.pkgs; [
    materialyoucolor
    pillow
  ];

  pythonImportsCheck = [ "caelestia" ];

  nativeBuildInputs = [ installShellFiles ];

  runtimeDeps = [
    swappy
    libnotify
    slurp
    wl-clipboard
    cliphist
    xdg-utils
    dart-sass
    grim
    fuzzel
    gpu-screen-recorder
    dconf
    killall
  ];

  makeWrapperArgs = [
    "--suffix"
    "PATH"
    ":"
    "${lib.makeBinPath finalAttrs.runtimeDeps}"
  ];

  env.SETUPTOOLS_SCM_PRETEND_VERSION = finalAttrs.version;

  postPatch = ''
    substituteInPlace src/caelestia/subcommands/{shell.py,screenshot.py} \
        --replace-fail '"qs", "-c", "caelestia"' '"caelestia-shell"'

    substituteInPlace src/caelestia/subcommands/toggle.py \
        --replace-fail '["todoist"]' '["todoist.desktop"]'
  '';

  postInstall = ''
    installShellCompletion completions/caelestia.fish
  '';

  meta = {
    description = "The main control script for the Caelestia Shell";
    homepage = "https://github.com/caelestia-dots/cli";
    license = lib.licenses.gpl3Only;
    mainProgram = "caelestia";
    maintainers = with lib.maintainers; [ rachalaraj ];
    platforms = lib.platforms.linux;
  };
})
