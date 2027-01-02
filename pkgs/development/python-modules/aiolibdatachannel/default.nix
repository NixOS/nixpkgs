{
  lib,
  buildPythonPackage,
  cmake,
  fetchFromGitHub,
  nanobind,
  ninja,
  openssl,
  pytest-asyncio,
  pytestCheckHook,
  scikit-build-core,
  setuptools-scm,
}:

buildPythonPackage (finalAttrs: {
  pname = "aiolibdatachannel";
  version = "2026.12.20";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "social-home-io";
    repo = "aiolibdatachannel";
    tag = finalAttrs.version;
    fetchSubmodules = true;
    hash = "sha256-/UL5QYToZDkCnIndIo4WPVSWekSMpbOFhe1iSFsvPdA=";
  };

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail 'setuptools-scm>=8,<9' 'setuptools-scm>=8'
  '';

  env.AIOLIB_REQUIRE_NATIVE = "1";

  nativeBuildInputs = [
    cmake
    ninja
  ];

  dontUseCmakeConfigure = true;

  build-system = [
    nanobind
    scikit-build-core
    setuptools-scm
  ];

  buildInputs = [
    openssl
  ];

  preCheck = ''
    rm -r aiolibdatachannel
  '';

  nativeCheckInputs = [
    openssl
    pytest-asyncio
    pytestCheckHook
  ];

  disabledTestPaths = [
    # require local networking
    "tests/test_async_iterators.py::test_ice_candidates_terminates_on_gathering_complete"
    "tests/test_callback_registration_deadlock.py::test_reregistering_callbacks_on_open_channel_does_not_deadlock"
    "tests/test_events.py::test_events_emits_expected_types_during_gathering"
    "tests/test_loopback.py::test_loopback_datachannel"
    "tests/test_loopback.py::test_send_after_drain_below_threshold_does_not_hang"
    "tests/test_loopback.py::test_send_input_types_round_trip"
    "tests/test_persistent_certificate.py::test_supplied_certificate_is_used_for_the_connection"
  ];

  pythonImportsCheck = [ "aiolibdatachannel" ];

  meta = {
    description = "asyncio-friendly Python wrapper for libdatachannel (WebRTC Data Channels)";
    homepage = "https://github.com/social-home-io/aiolibdatachannel";
    license = lib.licenses.mpl20;
    maintainers = with lib.maintainers; [ SuperSandro2000 ];
  };
})
