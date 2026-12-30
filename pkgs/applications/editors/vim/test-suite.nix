{
  lib,
  stdenv,
  vim,
  bashInteractive,
  glibtool,
  locale,
  perl,
  writableTmpDirAsHomeHook,
}:

# Vim's own test suite (src/testdir), run against the vim derivation.
vim.overrideAttrs (old: {
  pname = "${old.pname}-test-suite";

  doCheck = true;

  # The macOS pasteboard only exists in login sessions, not in the Nix daemon's.
  postPatch =
    old.postPatch
    + lib.optionalString stdenv.hostPlatform.isDarwin ''
      substituteInPlace src/clipboard.c --replace-fail \
        $'CLIPMETHOD_NONE;\n\tgoto exit;' \
        $'CLIPMETHOD_NONE;\n\tclip_init(FALSE);\n\tgoto exit;'
    '';

  env = old.env or { } // {
    # Test functions matching this Vim regex are skipped; see src/testdir/runtest.vim.
    TEST_SKIP_PAT = lib.concatMapStringsSep "\\|" (test: "^${test}(") (
      [
        # The screendump shows "/bin/sh" in the :terminal status line, so the
        # shell cannot be swapped for bash (see preCheck); the sandbox /bin/sh is
        # BusyBox ash, whose banner shows up in the dump.
        "Test_popup_drag_termwin"

        # GetLatestVimScripts downloads plugins from vim.org.
        "Test_glvs_default_tar_xz"
        "Test_glvs_default_vba_gz"
        "Test_glvs_default_vim_bz2"
        "Test_glvs_default_vmb"
      ]
      ++ lib.optionals stdenv.hostPlatform.isDarwin [
        # Expects the temporary directory to be a symlink into /private.
        "Test_terminal_sync_shell_dir"
      ]
    );
  };

  nativeCheckInputs =
    old.nativeCheckInputs or [ ]
    ++ [ writableTmpDirAsHomeHook ]
    ++ lib.optionals stdenv.hostPlatform.isDarwin [
      (glibtool.overrideAttrs { dontDisableStatic = true; })
      perl
      locale
    ];

  preCheck = ''
    export TERM=xterm

    # 'backupskip' defaults to include $TMPDIR/*, $TEMP/* and $TMP/*, and the
    # build directory is inside all of them, so Vim would never write backups
    # of the test files.
    export TMPDIR=$(mktemp -d)
    export TEMP=$TMPDIR TMP=$TMPDIR

    # Vim exits when it reads EOF on stdin, which /dev/null in the sandbox gives
    # it immediately: every test that waits for typeahead (getchar(), mappings,
    # 'writedelay', ...) kills the rest of its file. A FIFO opened read-write
    # never reaches EOF.
    mkfifo "$TMPDIR/stdin"

    # These tests run :terminal with /bin/sh, which is BusyBox ash in the
    # sandbox; its banner shows up in the screendumps.
    substituteInPlace src/testdir/test_popupwin.vim \
      --replace-fail "shell=/bin/sh" "shell=${lib.getExe' bashInteractive "sh"}"
  '';

  checkPhase = ''
    runHook preCheck
    make test <>"$TMPDIR/stdin"
    runHook postCheck
  '';
})
