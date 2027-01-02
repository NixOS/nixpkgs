{
  lib,
  fetchFromGitHub,
  python3Packages,
  stdenv,
  libnotify,
  versionCheckHook,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "tg";
  version = "0.37.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "paul-nameless";
    repo = "tg";
    tag = "v${finalAttrs.version}";
    hash = "sha256-BjWK7/P/xQ6M/JVBr+wulfFC89zN0DrnPT2n91GGmQU=";
  };

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail "uv_build>=0.13.7,<0.14" "uv_build"
  ''
  + lib.optionalString (!stdenv.hostPlatform.isDarwin) ''
    # Fix notifications on platforms other than darwin by providing notify-send
    sed -i 's|^NOTIFY_CMD = .*|NOTIFY_CMD = "${libnotify}/bin/notify-send {title} {message} -i {icon_path}"|' tg/config.py
  '';

  build-system = [ python3Packages.uv-build ];

  dependencies = with python3Packages; [
    python-telegram
    qrcode
    standard-mailcap
  ];

  nativeCheckInputs = [ python3Packages.pytestCheckHook ];
  disabledTests = [ "test_timeout_kills_the_whole_group" ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  __darwinAllowLocalNetworking = true;

  meta = {
    description = "Terminal client for telegram";
    mainProgram = "tg";
    homepage = "https://github.com/paul-nameless/tg";
    license = lib.licenses.unlicense;
    maintainers = with lib.maintainers; [ sikmir ];
  };
})
