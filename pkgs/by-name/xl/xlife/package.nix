{
  lib,
  stdenv,
  fetchurl,
  libx11,
  imake,
  gccmakedep,
  gawk,
  installShellFiles,
  directoryListingUpdater,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "xlife";
  version = "6.7.6";

  src = fetchurl {
    url = "http://litwr2.atspace.eu/xlife/xlife-${finalAttrs.version}.tar.bz2";
    hash = "sha256-qdQqJEG7Kw+C9Sna6skYLujLbymkB0jS7qeRrFfdCeE=";
  };

  sourceRoot = "xlife-6.7";

  # The tarball holds the 6.7 sources and one patch per later release
  prePatch = ''
    patch -p1 < ../xlife6.7to6.7.1.patch
    patch -p1 < ../xlife6.7.1to6.7.2.patch
    patch -p1 < ../xlife6.7.2to6.7.3.patch
    patch -p1 < ../xlife6.7.3to6.7.4.patch
    patch -p1 < ../xlife6.7.4to6.7.5.patch
    patch -p1 < ../xlife6.7.5to6.7.6.patch
  '';

  patches = [
    # Xwayland has no core fonts by default
    ./fallback-to-fixed-font.patch
  ];

  postPatch = ''
    substituteInPlace Imakefile \
      --replace-fail /usr/share/xlife $out/share/xlife
    substituteInPlace table2r \
      --replace-fail GAWKPATH ${lib.getExe gawk}
  '';

  nativeBuildInputs = [
    imake
    gccmakedep
    installShellFiles
  ];
  buildInputs = [ libx11 ];

  hardeningDisable = [ "format" ];
  # Old C with gnu89 inline semantics (fb_ins)
  env.NIX_CFLAGS_COMPILE = "-std=gnu89";

  installPhase = ''
    runHook preInstall

    install -Dm755 xlife gen-multirules table2r -t $out/bin
    ln -s xlife $out/bin/lifeconv
    installManPage --name xlife.6 xlife.man
    ln -s xlife.6 $out/share/man/man6/lifeconv.6
    mkdir -p $out/share/xlife
    cp -R patterns $out/share/xlife

    runHook postInstall
  '';

  passthru.updateScript = directoryListingUpdater {
    url = "http://litwr2.atspace.eu/xlife.php";
  };

  meta = {
    homepage = "http://litwr2.atspace.eu/xlife.php";
    description = "Conway's Game of Life and other cellular automata, for X";
    license = lib.licenses.hpndSellVariant;
    maintainers = with lib.maintainers; [
      djanatyn
      iedame
    ];
    mainProgram = "xlife";
    broken = stdenv.hostPlatform.isDarwin;
  };
})
