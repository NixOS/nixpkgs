{
  lib,
  aiofiles,
  aiohttp,
  aioresponses,
  asyncclick,
  buildPythonPackage,
  fetchPypi,
  firebase-messaging,
  freezegun,
  hatchling,
  oauthlib,
  pytest-asyncio,
  pytest-freezer,
  pytest-mock,
  pytest-socket,
  pytestCheckHook,
  pytz,
  typing-extensions,
}:

buildPythonPackage (finalAttrs: {
  pname = "ring-doorbell";
  version = "0.11.2";
  pyproject = true;

  src = fetchPypi {
    pname = "ring_doorbell";
    inherit (finalAttrs) version;
    hash = "sha256-5m4qMLyx6znXSsPYCEVclM/wuO6PuINKHUAJzGmGJY8=";
  };

  postPatch = ''
    substituteInPlace ring_doorbell/listen/eventlistener.py ring_doorbell/webrtcstream.py \
      --replace-fail 'from async_timeout import timeout as asyncio_timeout' \
                     'from asyncio import timeout as asyncio_timeout'
  '';

  pythonRemoveDeps = [ "async-timeout" ];

  pythonRelaxDeps = [ "requests-oauthlib" ];

  build-system = [ hatchling ];

  dependencies = [
    aiofiles
    aiohttp
    asyncclick
    firebase-messaging
    oauthlib
    pytz
    typing-extensions
  ];

  nativeCheckInputs = [
    aioresponses
    freezegun
    pytest-asyncio
    pytest-freezer
    pytest-mock
    pytest-socket
    pytestCheckHook
  ];

  pythonImportsCheck = [ "ring_doorbell" ];

  meta = {
    description = "Library to communicate with Ring Door Bell";
    homepage = "https://github.com/tchellomello/python-ring-doorbell";
    changelog = "https://github.com/tchellomello/python-ring-doorbell/blob/${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.lgpl3Plus;
    maintainers = with lib.maintainers; [ graham33 ];
    mainProgram = "ring-doorbell";
  };
})
