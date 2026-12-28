{ fetchpatch2 }:

let
  # Pygments 2.21 no longer escapes quotes in HTML.
  pygments221 = fetchpatch2 {
    name = "test-pygments-2.21.patch";
    url = "https://github.com/sphinx-doc/sphinx/commit/b04a2101295ac3fb725b16111eda0284b6da4cca.patch?full_index=1";
    # Both translation tests have the same context. Start the first hunk
    # near the first test on these older branches so patch picks the right one.
    postFetch = ''
      sed -i 's/^@@ -1638,6 +1638,11 @@/@@ -1500,6 +1500,11 @@/' "$out"
    '';
    hash = "sha256-DG5n0UL58Yk4IcZtInr9xvs24Q9xENqbHNCIYd4v0Nw=";
  };
in
{
  sphinx_8_1 = [
    # The Pygments 2.19 patch expects the annotations import in test_build_html_code.
    (fetchpatch2 {
      name = "test-html-import.patch";
      url = "https://github.com/sphinx-doc/sphinx/commit/3af48520d27e15a1c74c0d994ba8865d20894667.patch?full_index=1";
      includes = [ "tests/test_builders/test_build_html_code.py" ];
      hash = "sha256-lVR4nAuqVtFFzrx0Hnu/6vlshsw+1HCvC5jfwoVDfcE=";
    })
    (fetchpatch2 {
      name = "test-pygments-2.19.patch";
      url = "https://github.com/sphinx-doc/sphinx/commit/5ff3740063c1ac57f17ecd697bcd06cc1de4e75c.patch?full_index=1";
      # Skip a cleanup of a version check that differs in 8.1.
      excludes = [ "tests/test_highlighting.py" ];
      hash = "sha256-Zp1qn8kX9jcqcroqVZnuchg7eYsm8qTYf6A6YJ4HiRc=";
    })

    # Docutils 0.22 changed LaTeX labels and the state used by directives.
    (fetchpatch2 {
      name = "test-latex-labels.patch";
      url = "https://github.com/sphinx-doc/sphinx/commit/68d56109ff50dd81dd31d4a01e3dccbd006c50ee.patch?full_index=1";
      hash = "sha256-mwGUA79aiYncj72iH8d4iO5AjvAyBagVqGHoa2UyMWY=";
    })
    (fetchpatch2 {
      name = "test-directive-state.patch";
      url = "https://github.com/sphinx-doc/sphinx/commit/5355a78e790cef630d19a2ab47107b85c5d626e1.patch?full_index=1";
      # Only update the fixture. The xfail markers never landed in 8.1.
      hunks = [ 3 ];
      hash = "sha256-ld6j5Q4VU2uc11tmgXyjdsUdzCS3iOJWdB1HtfU6q7g=";
    })
    (fetchpatch2 {
      name = "test-directive-section-parents.patch";
      url = "https://github.com/sphinx-doc/sphinx/commit/0eae573102502030de6523def99f0b52d2ca2f41.patch?full_index=1";
      includes = [ "tests/test_util/test_util_docutils_sphinx_directive.py" ];
      # Remove section_parents without deleting an import absent in 8.1.
      hunks = [ 2 ];
      hash = "sha256-7BPYb7Nu7Jva9yyo8cp9a6dJ+h9cLYMRUZH8tnAy+8E=";
    })
    (fetchpatch2 {
      name = "test-directive-parent.patch";
      url = "https://github.com/sphinx-doc/sphinx/commit/56939e92c295c03220928fe192d15d433f67ff2e.patch?full_index=1";
      hash = "sha256-RKiplb6I3Yf2pOgAmTv4pDVxEsUbXfKe3OZoRhT4hXY=";
    })

    # Bring the viewcode fixture and its assertions in sync with the 2.21 fix.
    (fetchpatch2 {
      name = "test-viewcode-fixture.patch";
      url = "https://github.com/sphinx-doc/sphinx/commit/00ad109a39487c18bc02926dc78051fd3938a485.patch?full_index=1";
      includes = [ "tests/roots/test-ext-viewcode/spam/mod1.py" ];
      hash = "sha256-UnblBJcQ0X9TWmGUjMZfXoBY2jZbr5ELPm0ZfJqVkHI=";
    })
    (fetchpatch2 {
      name = "test-viewcode-docstrings.patch";
      url = "https://github.com/sphinx-doc/sphinx/commit/c4daa95c09acd8041d274d24f1c31c31d2adb0cf.patch?full_index=1";
      includes = [
        "tests/roots/test-ext-viewcode/spam/mod1.py"
        "tests/test_extensions/test_ext_viewcode.py"
      ];
      hash = "sha256-3ptBXAFfSMxQv+JXBv/qwHANnyV8ceC0PwV9C0afZ30=";
    })
    pygments221
  ];

  sphinx_9_0 = [
    # Support the updated English stemmer in Snowball 3.1.
    (fetchpatch2 {
      name = "fix-test-stemmer.patch";
      url = "https://github.com/sphinx-doc/sphinx/commit/c01b0eb640bbc3dbd8141f3ea08df9edaa78ab2c.patch?full_index=1";
      hash = "sha256-Zi2WoYMSRg2xvbocj9XhEmXPAEebBokl9XyuSEpDaF0=";
    })
    pygments221
  ];
}
