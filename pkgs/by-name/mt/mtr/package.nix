{
  stdenv,
  lib,
  fetchFromGitHub,
  fetchpatch2,
  autoreconfHook,
  pkg-config,
  libcap,
  ncurses,
  jansson,
  withGtk ? false,
  gtk3,
}:

stdenv.mkDerivation rec {
  pname = "mtr${lib.optionalString withGtk "-gui"}";
  version = "0.97";

  src = fetchFromGitHub {
    owner = "traviscross";
    repo = "mtr";
    rev = "v${version}";
    sha256 = "sha256-WTrghvHOaysXzJxqllhq/G9+rIsVIXznwtP0UodXQiw=";
  };

  patches = [
    # https://github.com/traviscross/mtr/pull/669
    (fetchpatch2 {
      url = "https://github.com/traviscross/mtr/commit/81fded1cf449af7f53ea537904dc13c520df8bd4.patch";
      hash = "sha256-1GlmoB8wLAZ2Awl1RQXQVoRMdv3nfyO3C85uXhT/jLQ=";
    })
  ];

  # we need this before autoreconfHook does its thing
  postPatch = ''
    echo ${version} > .tarball-version
  '';

  # and this after autoreconfHook has generated Makefile.in
  preConfigure = ''
    substituteInPlace Makefile.in \
      --replace ' install-exec-hook' ""
  '';

  configureFlags = lib.optional (!withGtk) "--without-gtk";

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
  ];

  buildInputs = [
    ncurses
    jansson
  ]
  ++ lib.optional withGtk gtk3
  ++ lib.optional stdenv.hostPlatform.isLinux libcap;

  enableParallelBuilding = true;

  outputs = [
    "out"
    "man"
  ];

  meta = {
    description = "Network diagnostics tool";
    homepage = "https://www.bitwizard.nl/mtr/";
    license = lib.licenses.gpl2Only;
    maintainers = with lib.maintainers; [
      koral
      raskin
      globin
      ryan4yin
    ];
    mainProgram = "mtr";
    platforms = lib.platforms.unix;
  };
}
