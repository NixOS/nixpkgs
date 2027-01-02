{
  buildPythonPackage,
  lib,
  fetchurl,
  stdenv,

  bliss,
  boost,
  cairomm_1_16,
  cgal,
  eigen_5,
  expat,
  fontconfig,
  gobject-introspection,
  gtk3,
  llvmPackages,
  matplotlib,
  mpfr,
  nauty,
  numpy,
  onetbb,
  pkg-config,
  pkgs,
  pycairo,
  pygobject3,
  python,
  scipy,
  zstandard,

  writableTmpDirAsHomeHook,

  gitUpdater,
}:

let
  nauty' = nauty.override { enableThreadsafe = true; };
in
buildPythonPackage (finalAttrs: {
  pname = "graph-tool";
  version = "4.6";
  pyproject = false;

  src = fetchurl {
    url = "https://downloads.skewed.de/graph-tool/graph-tool-${finalAttrs.version}.tar.bz2";
    hash = "sha256-W2GKCaybI/Unx/Wdk6Yk/CcnpF80UQkotgeBA3Jlk34=";
  };

  postPatch =
    # remove error messages about tput during build process without adding ncurses
    ''
      substituteInPlace configure \
        --replace-fail 'tput setaf $1' : \
        --replace-fail 'tput sgr0' :
    '';

  configureFlags =
    lib.mapAttrsToList (lib.withFeatureAs true) {
      boost-context = "boost_context";
      boost-coroutine = "boost_coroutine";
      boost-graph = "boost_graph";
      boost-iostreams = "boost_iostreams";
      boost-json = "boost_json";
      boost-regex = "boost_regex";
      cgal = lib.getDev cgal;
      python-module-path = "${placeholder "out"}/${python.sitePackages}";
    }
    ++ map (library: lib.withFeature true "system-" + library) [
      "bliss"
      "eigen"
      "nauty"
    ]
    ++ [
      # CXXFLAGS defaults to "-g -O2", if unset.
      # "-g" produces debugging information, which significantly increases
      # resource requirements during compilation, but is not necessary as we
      # subsequently strip the binaries.
      # "-ftemplate-backtrace-limit=1" reduces the number of template
      # instantiation notes per warning in order to reduce the log file size.
      # "-O3" is also used by upstream.
      "CXXFLAGS=-ftemplate-backtrace-limit=1 -O3"
    ]
    ++
      lib.optionals stdenv.cc.isGNU
        # enable GCC's link-time optimizer in order to reduce compilation time and memory usage during compilation
        # https://graph-tool.skewed.de/installation.html#memory-requirements-for-compilation
        # https://git.skewed.de/count0/graph-tool/-/issues/798#note_5626
        [ "MOD_CXXFLAGS=-flto" ];

  enableParallelBuilding = true;

  nativeBuildInputs = [ pkg-config ];

  # https://graph-tool.skewed.de/installation.html#manual-compilation
  buildInputs = [
    bliss
    pkgs.boost
    boost
    cairomm_1_16
    cgal
    eigen_5
    expat
    mpfr
    nauty'
    onetbb
  ]
  ++ lib.optionals stdenv.cc.isClang [ llvmPackages.openmp ];

  dependencies = [
    gtk3
    matplotlib
    numpy
    pycairo
    pygobject3
    scipy
    zstandard
  ];

  propagatedNativeBuildInputs = [ gobject-introspection ];

  nativeCheckInputs = [ writableTmpDirAsHomeHook ];

  preInstallCheck =
    # avoid warnings about Matplotlib and Fontconfig configuration issues
    ''
      export FONTCONFIG_FILE=${fontconfig.out}/etc/fonts/fonts.conf
    '';

  pythonImportsCheck = [ "graph_tool.all" ];

  passthru.updateScript = gitUpdater {
    url = "https://git.skewed.de/count0/graph-tool";
    rev-prefix = "release-";
  };

  meta = {
    description = "Python module for manipulation and statistical analysis of graphs";
    homepage = "https://graph-tool.skewed.de";
    changelog = "https://git.skewed.de/count0/graph-tool/commits/release-${finalAttrs.version}";
    license = lib.licenses.lgpl3Plus;
    maintainers = [ lib.maintainers.mjoerg ];
    broken = stdenv.cc.isClang && lib.versionOlder stdenv.cc.version "22";
  };
})
