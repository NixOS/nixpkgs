{
  lib,
  stdenv,
  buildPythonPackage,
  fetchFromGitHub,
  texliveInfraOnly,

  # build-system
  uv-build,

  # buildInputs
  cairo,

  # dependencies
  av,
  beautifulsoup4,
  click,
  cloup,
  decorator,
  isosurfaces,
  manimpango,
  mapbox-earcut,
  moderngl,
  moderngl-window,
  networkx,
  numpy,
  pillow,
  pycairo,
  pydub,
  pygments,
  rich,
  scipy,
  screeninfo,
  skia-pathops,
  srt,
  svgelements,
  tqdm,
  typing-extensions,
  watchdog,
  pythonAtLeast,
  audioop-lts,

  # optional-dependencies
  jupyterlab,
  notebook,
  typst,

  # tests
  ffmpeg,
  pytest-cov-stub,
  pytest-xdist,
  pytestCheckHook,
  versionCheckHook,
}:

let
  # According to ManimCommunity documentation manim uses tex-packages packaged
  # in a custom distribution called "manim-latex",
  #
  #   https://community.chocolatey.org/packages/manim-latex#files
  #
  # which includes another custom distribution called tinytex, for which the
  # package list can be found at
  #
  #   https://github.com/yihui/tinytex/blob/master/tools/pkgs-custom.txt
  #
  # these two combined add up to:
  manim-tinytex = texliveInfraOnly.withPackages (
    ps: with ps; [

      # tinytex
      amsfonts
      amsmath
      atbegshi
      atveryend
      auxhook
      babel
      bibtex
      bigintcalc
      bitset
      booktabs
      cm
      dehyph
      dvipdfmx
      dvips
      ec
      epstopdf-pkg
      etex
      etexcmds
      etoolbox
      euenc
      everyshi
      fancyvrb
      filehook
      firstaid
      float
      fontspec
      framed
      geometry
      gettitlestring
      glyphlist
      graphics
      graphics-cfg
      graphics-def
      grffile
      helvetic
      hycolor
      hyperref
      hyph-utf8
      iftex
      inconsolata
      infwarerr
      intcalc
      knuth-lib
      kvdefinekeys
      kvoptions
      kvsetkeys
      l3backend
      l3kernel
      l3packages
      latex
      latex-amsmath-dev
      latex-bin
      latex-fonts
      latex-tools-dev
      latexconfig
      latexmk
      letltxmacro
      lm
      lm-math
      ltxcmds
      lua-alt-getopt
      luahbtex
      lualatex-math
      lualibs
      luaotfload
      luatex
      mdwtools
      metafont
      mfware
      natbib
      pdfescape
      pdftex
      pdftexcmds
      plain
      psnfss
      refcount
      rerunfilecheck
      stringenc
      tex
      tex-ini-files
      times
      tipa
      tools
      unicode-data
      unicode-math
      uniquecounter
      url
      xcolor
      xetex
      xetexconfig
      xkeyval
      xunicode
      zapfding

      # manim-latex
      standalone
      everysel
      preview
      doublestroke
      setspace
      rsfs
      relsize
      ragged2e
      fundus-calligra
      microtype
      wasysym
      physics
      dvisvgm
      jknapltx
      wasy
      cm-super
      babel-english
      gnu-freefont
      mathastext
      cbfonts-fd
    ]
  );
in
buildPythonPackage (finalAttrs: {
  pname = "manim";
  version = "0.22.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "ManimCommunity";
    repo = "manim";
    tag = "v${finalAttrs.version}";
    hash = "sha256-qeI2lUsRQ8Fzfa1q4qAfOynUC5vPMcr0U9txJicqsnY=";
  };

  patches = [
    ./pytest-report-header.patch

    # Parse modified SVGs from memory instead of a fixed temp file next to the source, which races
    # when tests load the same SVG in parallel
    ./svg-parse-race.patch
  ];

  postPatch =
    # nixpkgs still ships uv-build < 0.12.1
    ''
      substituteInPlace pyproject.toml \
        --replace-fail \
          "uv_build>=0.12.1,<0.13.0" \
          "uv_build"
    '';

  build-system = [
    uv-build
  ];

  buildInputs = [ cairo ];

  pythonRelaxDeps = [
    "skia-pathops"
  ];
  dependencies = [
    av
    beautifulsoup4
    click
    cloup
    decorator
    isosurfaces
    manimpango
    mapbox-earcut
    moderngl
    moderngl-window
    networkx
    numpy
    pillow
    pycairo
    pydub
    pygments
    rich
    scipy
    screeninfo
    skia-pathops
    srt
    svgelements
    tqdm
    typing-extensions
    watchdog
  ]
  ++ lib.optionals (pythonAtLeast "3.13") [
    audioop-lts
  ];

  optional-dependencies = {
    jupyterlab = [
      jupyterlab
      notebook
    ];
    # TODO package dearpygui
    # gui = [ dearpygui ];
    typst = [
      typst
    ];
  };

  makeWrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    (lib.makeBinPath [
      ffmpeg
      manim-tinytex
    ])
  ];

  nativeCheckInputs = [
    ffmpeg
    manim-tinytex
    pytest-cov-stub
    pytest-xdist
    pytestCheckHook
    typst
    versionCheckHook
  ];
  versionCheckKeepEnvironment = [ "HOME" ];

  # about 45 of ~1050 tests failing mostly due to demand for display
  disabledTests = import ./failing_tests.nix;

  __impureHostDeps = lib.optionals stdenv.hostPlatform.isDarwin [
    # Without system fonts, CoreText falls back to LastResort (which draws a box for every glyph,
    # whitespace included) and text-related tests fail
    "/System/Library/Fonts"
  ];

  pythonImportsCheck = [ "manim" ];

  meta = {
    description = "Animation engine for explanatory math videos - Community version";
    longDescription = ''
      Manim is an animation engine for explanatory math videos. It's used to
      create precise animations programmatically, as seen in the videos of
      3Blue1Brown on YouTube. This is the community maintained version of
      manim.
    '';
    mainProgram = "manim";
    changelog = "https://github.com/ManimCommunity/manim/releases/tag/${finalAttrs.src.tag}";
    homepage = "https://github.com/ManimCommunity/manim";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      osbm
      ivyfanchiang
      haansn08
    ];
  };
})
