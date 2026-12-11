{
  lib,
  stdenv,
  fetchFromGitHub,
  makeWrapper,
  pandoc,
  installShellFiles,
  bashNonInteractive,
  perl,
  libxext,
  libx11,
  x11perf,
  libGLX,
  coreutils,
  unixtools,
  runtimeShell,
  targetPackages,
  gnugrep,
  gawk,
  withGL ? true,
  withX11perf ? true,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "unixbench";
  version = "6.0.1";

  src = fetchFromGitHub {
    owner = "kdlucas";
    repo = "byte-unixbench";
    tag = "v${finalAttrs.version}";
    hash = "sha256-wzhyOMN2brH8mP2PQ85Ud0kSoXu8826TdQz7h9hUR7k=";
  };

  patches = [
    ./common.patch
  ];

  patchFlags = [ "-p2" ];

  sourceRoot = "${finalAttrs.src.name}/UnixBench";

  postPatch = ''
    substituteInPlace Makefile \
      --replace-fail "-Wa,-q" ""

    substituteInPlace src/syscall.c \
      --replace-fail @coreutils@ "${coreutils}"
  '';

  strictDeps = true;
  __structuredAttrs = true;
  nativeBuildInputs = [
    makeWrapper
    pandoc
    installShellFiles
  ];

  buildInputs = [
    bashNonInteractive # Shebangs of pgms/multi.sh and pgms/tst.sh
    perl
  ]
  ++ lib.optionals withGL [
    libx11
    libxext
    libGLX
  ];

  runtimeDependencies = [
    coreutils
    unixtools.net-tools
    unixtools.locale
    targetPackages.stdenv.cc
    gnugrep
    gawk
  ]
  ++ lib.optionals withX11perf [
    x11perf
  ];

  makeFlags = [
    "CC=${stdenv.cc.targetPrefix}cc"
  ]
  ++ lib.optionals withGL [
    "GRAPHIC_TESTS=defined"
  ];

  env.NIX_CFLAGS_COMPILE = "-std=gnu89";

  installPhase = ''
    runHook preInstall
    mkdir -p $out/{bin,libexec,share}
    install -D Run $out/bin/ubench
    cp -r pgms $out/libexec/
    cp -r testdir $out/share/
    runHook postInstall
  '';

  postInstall = ''
    substituteInPlace USAGE \
      --replace-fail 'Run"' 'ubench"' \
      --replace-fail './Run' 'ubench' \
      --replace-fail 'Run ' 'ubench '
    pandoc -f rst -t man USAGE -o ubench.1
    installManPage ubench.1
  '';

  preFixup = ''
    substituteInPlace $out/libexec/pgms/multi.sh \
      --replace-fail '/bin/sh "$' '${runtimeShell} "$'

    substituteInPlace $out/bin/ubench \
      --subst-var out

    wrapProgram $out/bin/ubench \
      --prefix PATH : ${lib.makeBinPath finalAttrs.runtimeDependencies}
  '';

  meta = {
    description = "Basic indicator of the performance of a Unix-like system";
    homepage = "https://github.com/kdlucas/byte-unixbench";
    license = lib.licenses.gpl2Plus;
    mainProgram = "ubench";
    maintainers = with lib.maintainers; [ aleksana ];
    platforms = lib.platforms.unix;
  };
})
