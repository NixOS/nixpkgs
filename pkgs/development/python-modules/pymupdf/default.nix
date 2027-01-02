{
  lib,
  stdenv,
  buildPythonPackage,
  fetchFromGitHub,
  fetchpatch,
  python,
  pythonAtLeast,
  toPythonModule,

  # build-system
  clang,
  pipcl,
  psutil,
  setuptools,
  swig,

  # native dependencies
  freetype,
  harfbuzz,
  openjpeg,
  jbig2dec,
  libjpeg_turbo,
  gumbo,

  # dependencies
  mupdf,

  # tests
  pytestCheckHook,
  fonttools,
  pillow,
  pymupdf-fonts,

  # update
  nix-update-script,
}:

let
  # PyMuPDF needs the C++ bindings generated
  mupdf-cxx = mupdf.override {
    enableOcr = true;
    enableCxx = true;
    enablePython = true;
    enableBarcode = true;
    python3 = python;
  };
  mupdf-cxx-lib = toPythonModule (lib.getLib mupdf-cxx);
  mupdf-cxx-dev = lib.getDev mupdf-cxx;
in
buildPythonPackage (finalAttrs: {
  pname = "pymupdf";
  version = "1.28.2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "pymupdf";
    repo = "PyMuPDF";
    tag = finalAttrs.version;
    hash = "sha256-POrmdYO9SCVHc473aUY12MvwS/iYC/oPwBGBVSjZ78Q=";
  };

  patches = [
    # `conftest.py` tries to run `pip install` to install test dependencies.
    ./conftest-dont-pip-install.patch
    # CVE-2026-82035
    (fetchpatch {
      name = "extract_objects-avoid-path-escape-from-directory.patch";
      url = "https://github.com/pymupdf/PyMuPDF/commit/b2c8f3a859fed35c379a44df566f770dc3e18605.patch";
      hash = "sha256-YW1UtGhDJh69YKPCtZS7MqsisbltEKZeGMFU3RUQVHw=";
    })
    # SWIG 4.5 dropped Py2 compatibility macros; pymupdf patched its code accordingly
    (fetchpatch {
      name = "swig-4.5-compat.patch";
      url = "https://github.com/pymupdf/PyMuPDF/commit/d2ddf9032d61f8344cd06ab2c4bb077771047e22.patch";
      hash = "sha256-O3Si7is6gtGs0d/K8P0VrnZzWBGaC/7xKSm7ag1N6AY=";
    })
  ];

  # swig is not wrapped as Python package
  postPatch = ''
    substituteInPlace setup.py \
      --replace-fail "ret.append('swig')" "pass" \
      --replace-fail "ret.append('swig==4.3.1')" "pass"
  '';

  # pipcl's `build_extension` links with `$LD` and passes it compiler-driver
  # arguments, falling back to a bare `c++` when `LD` is unset. Link with the
  # (possibly target-prefixed) C++ compiler that pipcl already compiles with.
  preConfigure = ''
    export LD="$CXX"
  '';

  build-system = [
    clang
    pipcl
    swig
    setuptools
  ];

  dependencies = [
    mupdf-cxx-lib
  ];

  buildInputs = [
    freetype
    harfbuzz
    openjpeg
    jbig2dec
    libjpeg_turbo
    gumbo
  ];

  env = {
    # force using system MuPDF (must be defined in environment and empty)
    PYMUPDF_SETUP_MUPDF_BUILD = "";
    # Setup the name of the package away from the default 'libclang'
    PYMUPDF_SETUP_LIBCLANG = "clang";
    # provide MuPDF paths
    PYMUPDF_MUPDF_LIB = "${mupdf-cxx-lib}/lib";
    PYMUPDF_MUPDF_INCLUDE = "${mupdf-cxx-dev}/include";
  };

  # TODO: manually add mupdf rpath until upstream fixes it
  postInstall = lib.optionalString stdenv.hostPlatform.isDarwin ''
    for lib in */*.so $out/${python.sitePackages}/*/*.so; do
      install_name_tool -add_rpath ${mupdf-cxx-lib}/lib "$lib"
    done
  '';

  nativeCheckInputs = [
    pytestCheckHook
    fonttools
    pillow
    psutil
    pymupdf-fonts
  ];

  disabledTests = [
    # Do not lint code
    "test_codespell"
    "test_pylint"
    "test_flake8"
    "test_4751"
    # Upstream recommends disabling these when not using bundled MuPDF build
    "test_color_count"
    "test_3050"
    "test_textbox3"
    "test_3493"
    "test_4180"
    # Requires downloads
    "test_4457"
    "test_4445"
    "test_4533"
    "test_4702"
    # Not a git repository, so git ls-files fails
    "test_open2"
    # Segfaults in test_general.py::test_4907 with system MuPDF
    "test_4907"
    # Text comparison errors, likely due to version differences
    "test_3569"
    "test_5054"
    # assert 0.5341277982276387 == 0 (rounding difference)
    "test_5001"
    # Warnings text not empty
    "test_5049"
  ]
  ++ lib.optionals (pythonAtLeast "3.15") [
    # https://github.com/pymupdf/PyMuPDF/issues/5407
    "test_4392"
  ];

  disabledTestPaths = [
    # mad about markdown table formatting
    "tests/test_tables.py::test_markdown"

    # Do not lint code
    "tests/test_typing.py"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # Trace/BPT trap: 5 when getting widget options
    "tests/test_4505.py"
    "tests/test_widgets.py"

    # Tests memory usage which is machine-dependent
    # AssertionError: r1=403619840 r2=382353408 r=0.947310736756647.
    "tests/test_memory.py::test_4090"

    # https://github.com/pymupdf/PyMuPDF/issues/4988 triggered by
    # https://github.com/swig/swig/issues/3279
    "tests/test_font.py::test_load_system_font"
    "tests/test_general.py::test_add_ink_annot"
    "tests/test_general.py::test_2533"
    "tests/test_general.py::test_2506"
    "tests/test_general.py::test_2093"
    "tests/test_general.py::test_2430"
    "tests/test_general.py::test_2553"
    "tests/test_general.py::test_2736"
    "tests/test_general.py::test_subset_fonts"
    "tests/test_general.py::test_2957_2"
    "tests/test_general.py::test_707560"
    "tests/test_general.py::test_3140"
    "tests/test_general.py::test_3654"
    "tests/test_general.py::test_3624"
    "tests/test_general.py::test_4415"
    "tests/test_general.py::test_4496"
    "tests/test_general.py::test_4590"
    "tests/test_general.py::test_4712"
    "tests/test_general.py::test_4712m"
    "tests/test_general.py::test_4902"
    "tests/test_imagebbox.py::test_bboxlog"
    "tests/test_imagebbox.py::test_image_bbox"
    "tests/test_insertpdf.py::test_issue1417_insertpdf_in_loop"
    "tests/test_mupdf_regressions.py::test_707673"
    "tests/test_mupdf_regressions.py::test_3376"
    "tests/test_nonpdf.py::test_pageids"
    "tests/test_objectstreams.py::test_objectstream1"
    "tests/test_objectstreams.py::test_objectstream2"
    "tests/test_objectstreams.py::test_objectstream3"
    "tests/test_pagedelete.py::test_3094"
    "tests/test_pixmap.py::test_pdfpixmap"
    "tests/test_pixmap.py::test_3854"
    "tests/test_pixmap.py::test_4155"
    "tests/test_pixmap.py::test_4699"
    "tests/test_remove-rotation.py::test_remove_rotation"
    "tests/test_spikes.py::test_spikes"
    "tests/test_story.py::test_story"
    "tests/test_story.py::test_2753"
    "tests/test_story.py::test_fit_springer"
    "tests/test_story.py::test_write_stabilized_with_links"
    "tests/test_story.py::test_3813"
    "tests/test_tables.py::test_2979"
    "tests/test_tables.py::test_strict_lines"
    "tests/test_tables.py::test_3148"
    "tests/test_tables.py::test_battery_file"
    "tests/test_tables.py::test_dotted_grid"
    "tests/test_textbox.py::test_textbox4"
    "tests/test_textbox.py::test_2637"
    "tests/test_textbox.py::test_htmlbox1"
    "tests/test_textbox.py::test_htmlbox2"
    "tests/test_textbox.py::test_htmlbox3"
    "tests/test_textbox.py::test_3559"
    "tests/test_textbox.py::test_3916"
    "tests/test_textbox.py::test_4613"
    "tests/test_textextract.py::test_extract4"
    "tests/test_textextract.py::test_3197"
    "tests/test_textextract.py::test_3705"
    "tests/test_textextract.py::test_4147"
    "tests/test_textextract.py::test_4179"
    "tests/test_textextract.py::test_extendable_textpage"
    "tests/test_textextract.py::test_4503"
    "tests/test_toc.py::test_simple_toc"
    "tests/test_toc.py::test_3400"
  ];

  pythonImportsCheck = [
    "pymupdf"
    "fitz"
  ];

  preCheck = ''
    export PATH="$out/bin:$PATH";

    # Fixes at least one test; see:
    # * <https://github.com/pymupdf/PyMuPDF/blob/refs/tags/1.25.1/scripts/sysinstall.py#L390>
    # * <https://github.com/pymupdf/PyMuPDF/blob/refs/tags/1.25.1/tests/test_pixmap.py#L425-L428>
    export PYMUPDF_SYSINSTALL_TEST=1
  '';

  # Filter out `internal`, platform-specific, etc. releases
  passthru.updateScript = nix-update-script {
    extraArgs = [ "--version-regex=([\\d]+\\.[\\d]+\\.[\\d]+(\\.[\\d]+)?)" ];
  };

  meta = {
    description = "Python bindings for MuPDF's rendering library";
    homepage = "https://github.com/pymupdf/PyMuPDF";
    changelog = "https://github.com/pymupdf/PyMuPDF/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [ sarahec ];
    platforms = lib.platforms.unix;
  };
})
