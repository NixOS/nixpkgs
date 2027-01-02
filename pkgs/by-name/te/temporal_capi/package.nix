{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,
  testers,
  pkg-config,
  validatePkgConfig,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "temporal_capi";
  version = "0.2.6";

  src = fetchFromGitHub {
    owner = "boa-dev";
    repo = "temporal";
    tag = "v${finalAttrs.version}";
    hash = "sha256-nKE5n/ingB/+sEPJvpUQVsjCn+4/EPpcfZAM91CCZDE=";
  };

  __structuredAttrs = true;
  outputs = [
    "out"
    "dev"
  ];

  cargoHash = "sha256-sE4I1TW6XEgdqcPL0kRHQ+usb1UYIvbf8ujpJHu4LXo=";

  postPatch = ''
    # Force crate-type to include staticlib
    echo '
    [lib]
    crate-type = ["${if stdenv.hostPlatform.isStatic then "staticlib" else "cdylib"}"]
    ' >> temporal_capi/Cargo.toml
  '';

  cargoBuildFlags = [
    "--package"
    "temporal_capi"
    "--features"
    "zoneinfo64,compiled_data"
  ];
  nativeBuildInputs = [ validatePkgConfig ];

  installPhase = ''
    runHook preInstall

    install -Dm644 target/*/release/libtemporal_capi.* -t $out/lib

    install -Dm644 -t $out/include/temporal_rs \
      temporal_capi/bindings/cpp/temporal_rs/*.hpp
    install -Dm644 -t $out/include \
      temporal_capi/bindings/c/*.h

    runHook postInstall
  '';
  postInstall = ''
    mkdir $out/lib/pkgconfig
    cat -> $out/lib/pkgconfig/temporal_capi.pc <<EOF
    prefix=$out
    exec_prefix=\''${prefix}
    libdir=\''${exec_prefix}/lib
    includedir=\''${prefix}/include

    Name: temporal_capi
    Description: C API for temporal_rs
    Version: ${finalAttrs.version}
    Libs: -L\''${libdir} -ltemporal_capi
    Cflags: -I\''${includedir}
    EOF
  '';
  postFixup = lib.optionalString (stdenv.hostPlatform.isDarwin && !stdenv.hostPlatform.isStatic) ''
    ${stdenv.cc.targetPrefix}install_name_tool -id "$out/lib/libtemporal_capi.dylib" "$out/lib/libtemporal_capi.dylib"
  '';

  # We don't want to run Rust checks, we only check the resulting lib using C/C++ in the installCheckPhase.
  doCheck = false;
  doInstallCheck = stdenv.buildPlatform.canExecute stdenv.hostPlatform;
  nativeInstallCheckInputs = [
    stdenv.cc
    pkg-config
  ];
  installCheckPhase = ''
    runHook preInstallCheck

    CFLAGS=$(PKG_CONFIG_PATH="$dev/lib/pkgconfig" "$PKG_CONFIG" --cflags temporal_capi)
    LIBS=$(PKG_CONFIG_PATH="$dev/lib/pkgconfig" "$PKG_CONFIG" --libs temporal_capi)
    "$CC" $CFLAGS temporal_capi/tests/c/simple.c -o c_test $LIBS
    ./c_test
    "$CXX" $CFLAGS temporal_capi/tests/cpp/simple.cpp -o cpp_test $LIBS
    ./cpp_test

    runHook postInstallCheck
  '';

  passthru.tests = {
    pkg-config = testers.hasPkgConfigModules {
      package = finalAttrs.finalPackage;
    };
    updateScript = nix-update-script { };
  };

  meta = {
    description = "A Rust implementation of ECMAScript's Temporal API";
    homepage = "https://github.com/boa-dev/temporal";
    changelog = "https://github.com/boa-dev/temporal/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = with lib.licenses; [
      asl20
      mit
    ];
    maintainers = with lib.maintainers; [ aduh95 ];
    pkgConfigModules = [ "temporal_capi" ];
  };
})
