{
  lib,
  stdenv,
  fetchFromSourcehut,
  python3Packages,
  copyDesktopItems,
  desktopToDarwinBundle,
  makeDesktopItem,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "brutalmaze";
  version = "1.1.1";
  pyproject = true;

  src = fetchFromSourcehut {
    owner = "~cnx";
    repo = "brutalmaze";
    tag = finalAttrs.version;
    hash = "sha256-nrylnCmGOvVAYdB6oiqRy9TVqEqFe02MvL6iM3AsINQ=";
  };

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail "pygame" "pygame-ce"
  '';

  build-system = with python3Packages; [
    flit-core_3
  ];

  nativeBuildInputs = [
    copyDesktopItems
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [ desktopToDarwinBundle ];

  dependencies = with python3Packages; [
    loca
    palace
    pygame-ce
  ];

  doCheck = false; # there's no test

  desktopItems = [
    (makeDesktopItem {
      name = "brutalmaze";
      desktopName = "Brutal Maze";
      comment = "Minimalist thrilling shoot 'em up game";
      exec = "brutalmaze";
      icon = "brutalmaze";
      categories = [
        "Game"
        "ArcadeGame"
      ];
    })
  ];

  postInstall = ''
    install -Dm644 docs/source/icon.svg $out/share/icons/hicolor/scalable/apps/brutalmaze.svg
  '';

  meta = {
    description = "Minimalist thrilling shoot 'em up game";
    mainProgram = "brutalmaze";
    homepage = "https://brutalmaze.readthedocs.io";
    license = lib.licenses.agpl3Plus;
    maintainers = with lib.maintainers; [
      iedame
      McSinyx
    ];
  };
})
