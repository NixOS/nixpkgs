{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  pkg-config,
  popt,
  bluezSupport ? stdenv.hostPlatform.isLinux,
  bluez,
  readlineSupport ? true,
  readline,
  enableConduits ? true,
  bison,
  enableLibpng ? true,
  libpng,
  enableLibusb ? true,
  libusb-compat-0_1,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "pilot-link";
  version = "0.15.0";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "desrod";
    repo = "pilot-link";
    tag = "v${finalAttrs.version}";
    hash = "sha256-MNckG+l34W7Maw+tQVczTp5aN8XAxPOa4df5TxXPkCQ=";
  };

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
  ]
  ++ lib.optionals enableConduits [ bison ];

  buildInputs = [
    popt
  ]
  ++ lib.optionals bluezSupport [ bluez ]
  ++ lib.optionals enableLibpng [ libpng ]
  ++ lib.optionals enableLibusb [ libusb-compat-0_1 ]
  ++ lib.optionals readlineSupport [ readline ];

  configureFlags = [
    "--with-libiconv"
  ]
  ++ lib.optionals enableConduits [ "--enable-conduits" ]
  ++ lib.optionals enableLibpng [ "--enable-libpng" ]
  ++ lib.optionals enableLibusb [ "--enable-libusb" ];

  enableParallelBuilding = true;

  meta = {
    description = "Suite of tools for connecting to PalmOS handheld devices";
    homepage = "https://github.com/desrod/pilot-link";
    license = lib.licenses.gpl2;
    maintainers = with lib.maintainers; [ PapayaJackal ];
  };
})
