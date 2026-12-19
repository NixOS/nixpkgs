{
  lib,
  stdenv,
  nixosTests,
  python3Packages,
  fetchFromGitHub,
  radicale,
}:

let
  pythonPackages = python3Packages.overrideScope (
    final: prev: {
      peewee = final.peewee_3;
    }
  );
in
pythonPackages.buildPythonApplication (finalAttrs: {
  pname = "etesync-dav";
  version = "0.37.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "etesync";
    repo = "etesync-dav";
    tag = "v${finalAttrs.version}";
    hash = "sha256-6QH0ps/lQ25V5Z2QSg3onYtd7mQnDHVz+oEss6b8wzg=";
  };

  build-system = with pythonPackages; [ setuptools hatchling ];

  pythonRelaxDeps = [ "radicale" ];

  dependencies =
    with pythonPackages;
    [
      appdirs
      etebase
      etesync
      flask
      flask-wtf
      msgpack
      (toPythonModule (radicale.override { python3 = python; }))
      requests
    ]
    ++ requests.optional-dependencies.socks;

  doCheck = false;

  passthru.tests = {
    inherit (nixosTests) etesync-dav;
  };

  meta = {
    homepage = "https://www.etesync.com";
    description = "Secure, end-to-end encrypted, and privacy respecting sync for contacts, calendars and tasks";
    mainProgram = "etesync-dav";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [
      valodim
    ];
    broken = stdenv.hostPlatform.isDarwin; # pyobjc-framework-Cocoa is missing
  };
})
