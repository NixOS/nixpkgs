{
  lib,
  stdenv,
  meson,
  fetchFromGitHub,
  gnutls,
  nettle,
  pkg-config,
  ninja,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "radcli";
  version = "2.0.2";

  src = fetchFromGitHub {
    owner = "radcli";
    repo = "radcli";
    tag = finalAttrs.version;
    hash = "sha256-WJ+kURAdAFr8JGIZQIapeRp7emURtx2cQtBQRHUi/cw=";
  };

  postPatch = ''
    patchShebangs tests
  '';

  nativeBuildInputs = [
    meson
    pkg-config
    ninja
  ];

  buildInputs = [
    gnutls
    nettle
  ];

  mesonFlags = [
    (lib.mesonEnable "docs" false) # ERROR: Program 'doxy2man' not found or not executable
  ];

  __structuredAttrs = true;
  strictDeps = true;

  doCheck = true;

  disabledTests = [
    "radcli:request"
    "radcli:aaa2"
    "radcli:config-unit"
    "radcli:request-set-timeout"
  ];

  meta = {
    description = "Simple RADIUS client library";
    homepage = "https://github.com/radcli/radcli";
    changelog = "https://github.com/radcli/radcli/blob/${finalAttrs.version}/NEWS";
    license = lib.licenses.bsd2;
    maintainers = with lib.maintainers; [ fab ];
    mainProgram = "radcli";
    platforms = lib.platforms.all;
  };
})
