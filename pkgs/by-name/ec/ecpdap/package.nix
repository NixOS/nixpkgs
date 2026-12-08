{
  lib,
  fetchFromGitHub,
  rustPlatform,
  pkg-config,
  libusb1,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "ecpdap";
  version = "0.4.0";

  src = fetchFromGitHub {
    owner = "adamgreig";
    repo = "ecpdap";
    rev = "v${finalAttrs.version}";
    sha256 = "sha256-/sv/6oZBqnq/dgS5zz52PbBc9rqRVYZim+3rf5wn+NU=";
  };

  cargoHash = "sha256-qdc6nuvjjyEOwQ5tM0vz+BptLkyIBqNhxEFED0XHUwM=";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [ libusb1 ];

  doInstallCheck = true;

  postInstall = ''
    mkdir -p $out/etc/udev/rules.d
    cp drivers/*.rules $out/etc/udev/rules.d
  '';

  meta = {
    description = "Tool to program ECP5 FPGAs";
    mainProgram = "ecpdap";
    longDescription = ''
      ECPDAP allows you to program ECP5 FPGAs and attached SPI flash
      using CMSIS-DAP probes in JTAG mode.
    '';
    homepage = "https://github.com/adamgreig/ecpdap";
    license = lib.licenses.asl20;
    maintainers = [ ];
  };
})
