{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  makeWrapper,
  gitUpdater,
  hunspell,
  marisa,
  pkg-config,
  python3,
  sqlite,
  tinyxml-2,
  withHunspell ? true,
}:
let
  python = python3.withPackages (p: [
    p.marisa
    p.numpy
  ]);
in
stdenv.mkDerivation (finalAttrs: {
  pname = "presage";
  version = "2.1.0";

  src = fetchFromGitHub {
    owner = "sailfish-keyboard";
    repo = "presage";
    tag = finalAttrs.version;
    hash = "sha256-Cr/HESjAJI3QMFDQWXR/kQMeWN098PmI2aO6pysWrhE=";
  };

  outputs = [
    "bin"
    "data"
    "dev"
    "lib"
    "out"
  ];

  strictDeps = true;

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
    makeWrapper
  ];

  buildInputs = [
    marisa
    sqlite
    tinyxml-2
  ]
  ++ lib.optional withHunspell hunspell;

  patches = [
    # https://github.com/sailfish-keyboard/presage/pull/50
    ./0001-Drop-hardcoded-default-profile.patch
    ./0002-Make-hunspell-optional.patch
  ]
  ++ lib.optional (!withHunspell) ./drop-hunspell-xml-config.patch;

  configureFlags = [
    "--enable-documentation"
    "--localstatedir=/var"
  ]
  ++ lib.optional (!withHunspell) "--disable-hunspell";

  __structuredAttrs = true;

  postInstall = ''
    # Replace example data with empty database to reduce closure size
    mkdir -p "$data"
    mv "$out"/share "$data"
    cp -f packaging/sailfish/presage.xml "$out"/etc/presage.xml
    substituteInPlace "$out"/etc/presage.xml --replace-fail \
      "/usr/share" "$out/share"
    mkdir -p "$out"/share/presage
    cp -r packaging/sailfish/database_empty{,.db} "$out"/share/presage

    # Install helpful tools
    mkdir -p "$bin"/bin
    cp utils/sqlite2marisa.py "$bin"/bin/.sqlite2marisa-unwrapped
    makeWrapper ${python.interpreter} "$bin"/bin/sqlite2marisa \
      --add-flag "$bin"/bin/.sqlite2marisa-unwrapped
  '';

  passthru = {
    updateScript = gitUpdater { };
  };

  meta = {
    description = "Intelligent predictive text entry system";
    homepage = "https://github.com/sailfish-keyboard/presage";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [ ungeskriptet ];
  };
})
