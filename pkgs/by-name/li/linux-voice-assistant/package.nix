{
  fetchFromGitHub,
  iproute2,
  lib,
  nixosTests,
  python3Packages,
  which,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "linux-voice-assistant";
  version = "2.2.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "OHF-Voice";
    repo = "linux-voice-assistant";
    tag = "v${finalAttrs.version}";
    hash = "sha256-bj3Wzh9IM/XZHsvk80YXMjmf0FGFK0j99KJ/oniWrVw=";
  };

  build-system = with python3Packages; [
    setuptools
    setuptools-scm
  ];

  # Upstream pins an exact websockets version; nixpkgs is behind.
  pythonRelaxDeps = [ "websockets" ];
  # Provided by nixpkgs' `mpv`, whose dist name differs.
  pythonRemoveDeps = [ "python-mpv" ];

  dependencies = with python3Packages; [
    aioesphomeapi
    getmac
    mpv # PyPI name: python-mpv
    netifaces2
    numpy
    pulsectl-asyncio
    pymicro-wakeword
    pyopen-wakeword
    soundcard
    types-protobuf
    webrtc-noise-gain
    websockets
    zeroconf
  ];

  # netifaces2 finds the default gateway by running `which ip` and `ip`.
  makeWrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    (lib.makeBinPath [
      iproute2
      which
    ])
  ];

  # Default wake word and sound directories resolve to the module's parent (site-packages here), but the wheel doesn't ship them.
  postInstall = ''
    cp -r wakewords sounds $out/${python3Packages.python.sitePackages}/
  '';

  nativeCheckInputs = with python3Packages; [
    pytest-asyncio
    pytestCheckHook
  ];

  enabledTestPaths = [ "tests/unit" ];

  pythonImportsCheck = [ "linux_voice_assistant" ];

  passthru.tests = {
    inherit (nixosTests) linux-voice-assistant;
  };

  meta = {
    description = "Linux voice assistant for Home Assistant using the ESPHome protocol";
    homepage = "https://github.com/OHF-Voice/linux-voice-assistant";
    changelog = "https://github.com/OHF-Voice/linux-voice-assistant/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ charludo ];
    mainProgram = "linux-voice-assistant";
    platforms = lib.platforms.linux;
  };
})
