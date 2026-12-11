{
  lib,
  stdenv,
  fetchFromGitHub,
  qt6,
  mdbtools,
  p7zip,
  python3,
  sqlite,
  installShellFiles,

  # Whether to compile with XDG support
  # (See: https://gemba.github.io/skyscraper/XDG/)
  enableXdg ? false,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "skyscraper";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "3.21.1";
=======
<<<<<<< HEAD
  version = "3.21.1";
=======
  version = "3.21.2";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "3.21.2";
=======
  version = "3.21.1";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "Gemba";
    repo = "skyscraper";
    tag = finalAttrs.version;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-2jU5G6wdoInWhPYBIE9btknBHkRcxqwf9hHyEFCjIdY=";
=======
<<<<<<< HEAD
    hash = "sha256-2jU5G6wdoInWhPYBIE9btknBHkRcxqwf9hHyEFCjIdY=";
=======
    hash = "sha256-2YMKsPLIus+pCUqDzU1TTSwbt5Ukx6tgmmq6BTt2UE0=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-2YMKsPLIus+pCUqDzU1TTSwbt5Ukx6tgmmq6BTt2UE0=";
=======
    hash = "sha256-2jU5G6wdoInWhPYBIE9btknBHkRcxqwf9hHyEFCjIdY=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  strictDeps = true;

  nativeBuildInputs = [
    qt6.wrapQtAppsHook
    qt6.qmake
    installShellFiles
  ];

  buildInputs = [
    qt6.qtbase
    mdbtools
    sqlite
    python3
  ];

  postPatch = lib.optionalString enableXdg ''
    substituteInPlace skyscraper.pro --replace-fail "#DEFINES+=XDG" "DEFINES+=XDG"
  '';

  postInstall = ''
    installShellCompletion --cmd Skyscraper \
      --bash supplementary/bash-completion/Skyscraper.bash
  '';

  preFixup = ''
    qtWrapperArgs+=(--prefix PATH : ${lib.makeBinPath [ p7zip ]})
    chmod +x $out/bin/*.py
    sed -i '2i\\export PATH="${
      lib.makeBinPath [
        mdbtools
        sqlite
      ]
    }:$PATH"' \
      $out/bin/mdb2sqlite.sh
  '';

  env.PREFIX = placeholder "out";

  meta = {
    description = "Powerful and versatile game data scraper written in Qt and C++";
    homepage = "https://gemba.github.io/skyscraper/";
    downloadPage = "https://github.com/Gemba/skyscraper/releases/tag/${finalAttrs.version}";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ ashgoldofficial ];
    mainProgram = "Skyscraper";
    platforms = lib.platforms.linux;
  };
})
