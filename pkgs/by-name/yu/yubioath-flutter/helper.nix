{
  rustPlatform,
  pkg-config,
  udev,
  dbus,
  pcsclite,

  src,
  version,
  meta,
}:

rustPlatform.buildRustPackage {
  pname = "yubioath-flutter-helper";
  inherit src version meta;

  sourceRoot = "${src.name}/helper";

  cargoHash = "sha256-VeQiGySzWpW0Nh5QG4ADAKGrXcafzzFp7bFVSMBPjv8=";

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [
    udev
    dbus
    pcsclite
  ];

  postInstall = ''
    install -d $out/libexec/helper
    ln -fs $out/bin/authenticator-helper $out/libexec/helper/authenticator-helper
  '';

  __structuredAttrs = true;
}
