{
  lib,
  buildPythonPackage,
  cacert,
  pythonAtLeast,
  pythonOlder,
  fetchFromGitHub,
  fetchpatch2,
  isPyPy,

  # build-system
  flit-core,

  # dependencies
  babel,
  alabaster,
  docutils,
  imagesize,
  jinja2,
  packaging,
  pygments,
  requests,
  roman-numerals,
  snowballstemmer,
  sphinxcontrib-applehelp,
  sphinxcontrib-devhelp,
  sphinxcontrib-htmlhelp,
  sphinxcontrib-jsmath,
  sphinxcontrib-qthelp,
  sphinxcontrib-serializinghtml,
  sphinxcontrib-websupport,
  tomli,

  # check phase
  defusedxml,
  pytestCheckHook,
  pytest-xdist,
  typing-extensions,
  writableTmpDirAsHomeHook,

  # reverse dependencies to test
  breathe,
}:

let
  testPatches = import ./test-patches.nix { inherit fetchpatch2; };

  release =
    if pythonOlder "3.11" then
      {
        version = "8.1.3";
        hash = "sha256-AObNQz2gKoPHfvC5aoefynXfQMe3bnQpEx6KrLNQBoQ=";
        patches = [
          # Docutils 0.22 removed docutils.utils.roman.
          (fetchpatch2 {
            name = "docutils-roman.patch";
            url = "https://github.com/sphinx-doc/sphinx/commit/2dfb0b907d54b187b5ddc8d4b6490f106f4d51a9.patch?full_index=1";
            includes = [ "sphinx/writers/latex.py" ];
            hash = "sha256-jv/HMu29Gu+GCHAC0Myu/mggnWFw9hp1TWA1Cgqk9pQ=";
          })
        ]
        ++ testPatches.sphinx_8_1;
      }
    else if pythonOlder "3.12" then
      {
        version = "9.0.4";
        hash = "sha256-s8yYk8B2AOtPMriR0oDyZxwyZ48cNUl1224fQhDCUeQ=";
        patches = testPatches.sphinx_9_0;
      }
    else if pythonOlder "3.13" then
      {
        version = "9.1.1";
        hash = "sha256-0i+g+MGiF18Wibd19WWFgIHL/A5u1KxI9MpPu5tMbDE=";
      }
    else
      {
        version = "9.2.0";
        hash = "sha256-+rtGXOc8U2hd0Z1N8Y+ZucdgYFpppequSZ8ph6jB8dA=";
      };
in
buildPythonPackage (finalAttrs: {
  pname = "sphinx";
  inherit (release) version;
  pyproject = true;

  disabled = pythonOlder "3.10";

  src = fetchFromGitHub {
    owner = "sphinx-doc";
    repo = "sphinx";
    tag = "v${finalAttrs.version}";
    inherit (release) hash;
    postFetch = ''
      # Change ä to æ in file names, since ä can be encoded multiple ways on different
      # filesystems, leading to different hashes on different platforms.
      cd "$out";
      mv tests/roots/test-images/{testimäge,testimæge}.png
      sed -i 's/testimäge/testimæge/g' tests/{test_build*.py,roots/test-images/index.rst}
    '';
  };

  patches = release.patches or [ ];

  postPatch =
    if pythonOlder "3.11" then
      ''
        # Fix logging of undocumented modules (sphinx-doc/sphinx#13885).
        substituteInPlace sphinx/ext/coverage.py \
          --replace-fail 'but were not documented' 'but were not documented: %s'
      ''
    else
      null;

  build-system = [ flit-core ];

  dependencies = [
    alabaster
    babel
    docutils
    imagesize
    jinja2
    packaging
    pygments
    requests
    roman-numerals
    snowballstemmer
    sphinxcontrib-applehelp
    sphinxcontrib-devhelp
    sphinxcontrib-htmlhelp
    sphinxcontrib-jsmath
    sphinxcontrib-qthelp
    sphinxcontrib-serializinghtml
    # extra[docs]
    sphinxcontrib-websupport
  ]
  ++ lib.optional (pythonOlder "3.11") tomli;

  pythonRelaxDeps = [ "docutils" ];

  __darwinAllowLocalNetworking = true;

  nativeCheckInputs = [
    cacert
    defusedxml
    pytestCheckHook
    pytest-xdist
    typing-extensions
    writableTmpDirAsHomeHook
  ];

  disabledTestPaths = lib.optionals isPyPy [
    # PyPy internals differ. Autodoc tests moved in Sphinx 9.
    "tests/*/test_ext_autodoc.py"
    "tests/*/test_ext_autodoc_autoclass.py"
    "tests/*/test_ext_autodoc_autofunction.py"
    "tests/*/test_ext_autodoc_automodule.py"
    "tests/*/test_ext_autodoc_preserve_defaults.py"
    "tests/test_util/test_util_inspect.py"
    "tests/test_util/test_util_typing.py"
  ];

  disabledTests = [
    # requires network access
    "test_latex_images"
    # racy
    "test_defaults"
    "test_check_link_response_only"
    "test_anchors_ignored_for_url"
    "test_autodoc_default_options"
    "test_too_many_requests_retry_after_int_delay"
    # racy with pytest-xdist
    "test_domain_cpp_build_semicolon"
    "test_class_alias"
    "test_class_alias_having_doccomment"
    "test_class_alias_for_imported_object_having_doccomment"
    "test_decorators"
    "test_xml_warnings"
    # racy with too many threads
    # https://github.com/NixOS/nixpkgs/issues/353176
    "test_document_toc_only"
    # Assertion error
    "test_gettext_literalblock_additional"
    # Could not fetch remote image: http://localhost:7777/sphinx.png
    "test_copy_images"
    # ModuleNotFoundError: No module named 'fish_licence.halibut'
    "test_import_native_module_stubs"
    # Racy tex file creation
    "test_literalinclude_namedlink_latex"
    "test_literalinclude_caption_latex"
    # Racy local networking
    "test_load_mappings_cache"
    "test_load_mappings_cache_update"
    "test_load_mappings_cache_revert_update"
    # https://github.com/sphinx-doc/sphinx/pull/14683
    "test_cfunction"
  ]
  ++ lib.optionals (pythonAtLeast "3.14") [
    "test_autodoc_special_members"
    "test_is_invalid_builtin_class"
    "test_autosummary_generate_content_for_module_imported_members"
  ]
  ++ lib.optionals isPyPy [
    # PyPy has not __builtins__ which get asserted
    # https://doc.pypy.org/en/latest/cpython_differences.html#miscellaneous
    "test_autosummary_generate_content_for_module"
    "test_autosummary_generate_content_for_module_skipped"
    # Struct vs struct.Struct
    "test_restify"
    "test_stringify_annotation"
    "test_stringify_type_union_operator"
  ];

  passthru.tests = {
    inherit breathe;
  };

  meta = {
    description = "Python documentation generator";
    longDescription = ''
      Sphinx makes it easy to create intelligent and beautiful documentation.

      Here are some of Sphinx’s major features:
      - Output formats: HTML (including Windows HTML Help), LaTeX (for printable
        PDF versions), ePub, Texinfo, manual pages, plain text
      - Extensive cross-references: semantic markup and automatic links for
        functions, classes, citations, glossary terms and similar pieces of
        information
      - Hierarchical structure: easy definition of a document tree, with
        automatic links to siblings, parents and children
      - Automatic indices: general index as well as a language-specific module
        indices
      - Code handling: automatic highlighting using the Pygments highlighter
      - Extensions: automatic testing of code snippets, inclusion of docstrings
        from Python modules (API docs) via built-in extensions, and much more
        functionality via third-party extensions.
      - Themes: modify the look and feel of outputs via creating themes, and
        re-use many third-party themes.
      - Contributed extensions: dozens of extensions contributed by users; most
        of them installable from PyPI.

      Sphinx uses the reStructuredText markup language by default, and can read
      MyST markdown via third-party extensions. Both of these are powerful and
      straightforward to use, and have functionality for complex documentation
      and publishing workflows. They both build upon Docutils to parse and write
      documents.
    '';
    homepage = "https://www.sphinx-doc.org";
    changelog = "https://www.sphinx-doc.org/en/master/changes.html";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ ulysseszhan ];
  };
})
