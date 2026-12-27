{
  stdenv,
  lib,
  fetchFromGitHub,
  autoconf,
  automake,
  gnulib,
  m4,
  vala,
  gitMinimal,
  libtool,
  aspell,
  groff,
  pkg-config,
  glib,
  hunspell,
  hspell,
  nuspell,
  libvoikko,
  unittest-cpp,

  withHspell ? true,
  withAspell ? true,
  withHunspell ? true,
  withNuspell ? true,
  withVoikko ? true,
  withAppleSpell ? stdenv.hostPlatform.isDarwin,

}:

assert withAppleSpell -> stdenv.hostPlatform.isDarwin;

stdenv.mkDerivation (finalAttrs: {
  pname = "enchant";
  version = "2.8.22";

  outputs = [
    "out"
    "dev"
  ];

  src = fetchFromGitHub {
    owner = "rrthomas";
    repo = "enchant";
    tag = "v${finalAttrs.version}";
    hash = "sha256-3u24aaXNbPBRp1+ShRpHJFo+f96rxHZRVzvf8pB6g7w=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    autoconf
    automake
    libtool
    m4
    vala
    gitMinimal
    groff
    pkg-config
  ];

  buildInputs = [
    glib
  ]
  ++ lib.optionals withHunspell [
    hunspell
  ]
  ++ lib.optionals withNuspell [
    nuspell
  ]
  ++ lib.optionals withVoikko [
    libvoikko
  ];

  checkInputs = [
    unittest-cpp
  ];

  # libtool puts these to .la files
  propagatedBuildInputs =
    lib.optionals withHspell [
      hspell
    ]
    ++ lib.optionals withAspell [
      aspell
    ];

  enableParallelBuilding = true;

  doCheck = true;

  configureFlags = [
    "--enable-relocatable" # needed for tests
    (lib.withFeature withAspell "aspell")
    (lib.withFeature withHspell "hspell")
    (lib.withFeature withHunspell "hunspell")
    (lib.withFeature withNuspell "nuspell")
    (lib.withFeature withVoikko "voikko")
    (lib.withFeature withAppleSpell "applespell")
  ];

  preConfigure = ''
    LIBTOOLIZE=libtoolize ./bootstrap --no-git --gnulib-srcdir=${gnulib}
  '';

  meta = {
    description = "Generic spell checking library";
    homepage = "https://rrthomas.github.io/enchant/";
    license = lib.licenses.lgpl21Plus; # with extra provision for non-free checkers
    maintainers = with lib.maintainers; [ jtojnar ];
    platforms = lib.platforms.unix;
  };
})
