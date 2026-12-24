{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchpatch2,
  autoreconfHook,
  gtk3,
  jansson,
  libcap,
  ncurses,
  pkg-config,
  versionCheckHook,
  withGtk ? false,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "mtr${lib.optionalString withGtk "-gui"}";
  version = "0.97";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "traviscross";
    repo = "mtr";
    tag = "v${finalAttrs.version}";
    hash = "sha256-WTrghvHOaysXzJxqllhq/G9+rIsVIXznwtP0UodXQiw=";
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
    echo ${finalAttrs.version} > .tarball-version
  '';

  # and this after autoreconfHook has generated Makefile.in
  preConfigure = ''
    substituteInPlace Makefile.in \
      --replace-fail ' install-exec-hook' ""
  '';

  configureFlags = [
    (lib.withFeature withGtk "gtk")
  ];

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
  ];

  buildInputs = [
    ncurses
    jansson
  ]
  ++ lib.optionals withGtk [
    gtk3
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    libcap
  ];

  enableParallelBuilding = true;

  outputs = [
    "out"
    "man"
  ];

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  meta = {
    description = "Network diagnostics tool";
    homepage = "https://www.bitwizard.nl/mtr/";
    changelog = "https://github.com/traviscross/mtr/blob/${finalAttrs.src.tag}/NEWS";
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
})
