{
  lib,
  stdenv,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  bidict,
  immutabledict,
  packaging,
  typing-extensions,
  dbus-fast,
  rubicon-objc,
}:

buildPythonPackage (finalAttrs: {
  pname = "desktop-notifier";
  version = "6.3.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "SamSchott";
    repo = "desktop-notifier";
    tag = "v${finalAttrs.version}";
    hash = "sha256-b4y3o49eWqynhf3+dyWOzsBkg0ukJf1BQZ+bVRigCkk=";
  };

  build-system = [ setuptools ];

  dependencies = [
    bidict
    immutabledict
    packaging
    typing-extensions
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ dbus-fast ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [ rubicon-objc ];

  # no tests available, do the imports check instead
  doCheck = false;

  pythonImportsCheck = [ "desktop_notifier" ];

  meta = {
    description = "Python library for cross-platform desktop notifications";
    homepage = "https://github.com/samschott/desktop-notifier";
    changelog = "https://github.com/samschott/desktop-notifier/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ sfrijters ];
  };
})
