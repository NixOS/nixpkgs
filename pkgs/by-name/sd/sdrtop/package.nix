{
  lib,
  rustPlatform,
  fetchFromGitHub,
  makeWrapper,
  installShellFiles,
  rtl-sdr,
  hackrf,
  airspy,
  airspyhf,
  soapysdr,
  libusb1,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "sdrtop";
  version = "0.8.2";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "musithang";
    repo = "sdrtop";
    tag = "v${finalAttrs.version}";
    hash = "sha256-dHXi7z3/3cFuWh2vHTikpsu+QXzgyTxLS5VTf4gwh9E=";
  };

  cargoHash = "sha256-PoamlInsjq0+XOeXe1L2p67ubtc4zEtaVrKAkTzz/PQ=";

  nativeBuildInputs = [
    makeWrapper
    installShellFiles
  ];

  postPatch = ''
    # The process test moved to monas but still expects the old crate's name.
    substituteInPlace crates/monas/src/hardware/usb/linux.rs \
      --replace-fail 'c.contains("sdrtop")' 'c.contains(env!("CARGO_PKG_NAME"))'
  '';

  cargoBuildFlags = [
    "--bin"
    "sdrtop"
    "--bin"
    "monasd"
  ];

  postInstall = ''
    installManPage target/man/sdrtop.1 target/man/monasd.1
    install -Dm644 packaging/monasd.service $out/lib/systemd/system/monasd.service
    substituteInPlace $out/lib/systemd/system/monasd.service \
      --replace-fail /usr/local/bin/monasd $out/bin/monasd

    # Hardware libraries are dlopened by name, with no link-time dependencies.
    for program in sdrtop monasd; do
      wrapProgram $out/bin/$program \
        --prefix LD_LIBRARY_PATH : ${
          lib.makeLibraryPath [
            rtl-sdr
            hackrf
            airspy
            airspyhf
            soapysdr
            libusb1
          ]
        }
    done
  '';

  meta = {
    description = "Terminal SDR monitor with live spectrum, waterfall and signal diagnostics";
    homepage = "https://github.com/musithang/sdrtop";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ jtrv ];
    mainProgram = "sdrtop";
    platforms = lib.platforms.linux;
  };
})
