{
  lib,
  stdenv,
  buildPythonPackage,
  fetchFromGitHub,
  hatchling,
  ncurses,
  procps,
  pytest-rerunfailures,
  pytest-xdist,
  pytestCheckHook,
  tmux,
}:

buildPythonPackage (finalAttrs: {
  pname = "libtmux";
  version = "0.70.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "tmux-python";
    repo = "libtmux";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ogJ5ssBL0xU7GX+sw03L1i2DwDGJWaBrAVHz3iuNFCw=";
  };

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail '"--doctest-docutils-modules",' ""
    substituteInPlace tests/test_session.py \
      --replace-fail '"exec /bin/cat"' '"exec cat"'
  '';

  build-system = [ hatchling ];

  nativeCheckInputs = [
    ncurses
    procps
    pytestCheckHook
    pytest-rerunfailures
    pytest-xdist
    tmux
  ];

  enabledTestPaths = [ "tests" ];

  disabledTestPaths = [
    "tests/test_docs_capabilities.py"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [ "tests/test/test_retry.py" ];
  disabledTests = lib.optionals stdenv.hostPlatform.isDarwin [
    # basename for sleep is coreutils, not sleep
    "test_break_pane_no_name_uses_natural_name"
    # Fail with: 'no server running on /tmp/tmux-1000/libtmux_test8sorutj1'.
    "test_new_session_width_height"
    # AssertionError: assert '' == '$'
    "test_capture_pane"
    # AssertionError: assert '' == '$'
    "test_capture_pane_start"
    # AssertionError: assert '' == '$'
    "test_capture_pane_end"
    # IndexError: list index out of range
    "test_new_window_with_environment"
    # libtmux.exc.SocketPathTooLong: the socket under the build directory
    # exceeds the 103-byte limit for unix socket paths on Darwin
    "test_long_symlinked_tmpdir_is_measured_after_resolving"
    "test_server_context_manager_spares_the_default_socket"
    "test_server_sessions_missing_socket_returns_empty"
    # /tmp resolves to /private/tmp
    "test_unusable_tmux_tmpdir_falls_back_to_tmp"
    # assert 0 == 1: the first run of a new script can exceed the 0.2 s timeout
    # on Darwin, so the fake tmux is killed before it writes its PID file
    "test_tmux_cmd_timeout_kills_and_reaps_hanging_binary"
    "test_wedged_server_raises_command_timeout_instead_of_empty[raise_if_dead]"
    "test_wedged_server_is_alive_returns_false_quietly"
  ];

  pythonImportsCheck = [ "libtmux" ];

  __darwinAllowLocalNetworking = true;

  meta = {
    description = "Typed scripting library / ORM / API wrapper for tmux";
    homepage = "https://libtmux.git-pull.com/";
    changelog = "https://github.com/tmux-python/libtmux/raw/${finalAttrs.src.tag}/CHANGES";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ otavio ];
  };
})
