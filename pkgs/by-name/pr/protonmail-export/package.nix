{
  lib,
  stdenv,
  fetchFromGitHub,
<<<<<<< HEAD
<<<<<<< HEAD
  buildGoModule,
=======
<<<<<<< HEAD
  buildGoModule,
=======
  fetchGoModules,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  fetchGoModules,
=======
  buildGoModule,
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  cmake,
  curl,
  go,
  unzip,
  zip,

  catch2,
  cxxopts,
  fmt,

  versionCheckHook,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "protonmail-export";
  version = "1.0.6";

  src = fetchFromGitHub {
    owner = "ProtonMail";
    repo = "proton-mail-export";
    tag = "v${finalAttrs.version}";
    fetchSubmodules = true;
    hash = "sha256-ZYUqbxT9Aq3iaXdaCag4xstbrm9z9X435zm/Qz8OOyM=";
  };

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  goModules =
    (buildGoModule {
      inherit (finalAttrs) pname src version;
      sourceRoot = "${finalAttrs.src.name}/go-lib";
      vendorHash = "sha256-jtrfxKPFTiowllHDR7fo8GaeyhcPxAAXehBTk4bXKn8=";

      nativeBuildInputs = [ unzip ];

      proxyVendor = true;
    }).goModules;
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
  goModules = fetchGoModules {
    inherit (finalAttrs) pname src version;
    sourceRoot = "${finalAttrs.src.name}/go-lib";
    hash = "sha256-jtrfxKPFTiowllHDR7fo8GaeyhcPxAAXehBTk4bXKn8=";

    nativeBuildInputs = [ unzip ];

    proxyVendor = true;
  };
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  goModules =
    (buildGoModule {
      inherit (finalAttrs) pname src version;
      sourceRoot = "${finalAttrs.src.name}/go-lib";
      vendorHash = "sha256-jtrfxKPFTiowllHDR7fo8GaeyhcPxAAXehBTk4bXKn8=";

      nativeBuildInputs = [ unzip ];

      proxyVendor = true;
    }).goModules;
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  postPatch = ''
    echo "" > vcpkg/scripts/buildsystems/vcpkg.cmake

    substituteInPlace CMakeLists.txt \
      --replace-fail 'include(clang_tidy)' ''' \
      --replace-fail 'include(clang_format)' '''

    substituteInPlace lib/CMakeLists.txt \
      --replace-fail 'add_subdirectory(tests)' '''

    substituteInPlace cli/bin/main.cpp --replace-fail \
      'execPath = etcpp::getExecutableDir();' 'execPath = std::filesystem::u8path(std::getenv("HOME")) / ".config" / "protonmail-export";'
  '';

  preConfigure = ''
    export GOCACHE=$TMPDIR/go-cache
    export GOPATH=$TMPDIR/go
    export GOPROXY=file://$goModules
  '';

  nativeBuildInputs = [
    cmake
    curl
    go
    unzip
    zip
  ];

  buildInputs = [
    fmt
    catch2
    cxxopts
  ];

  postInstall =
    let
      so = "proton-mail-export${stdenv.hostPlatform.extensions.library}";
    in
    ''
      install -Dm644 $out/bin/${so} -t $out/lib
      rm -f $out/bin/${so}
    ''
    + lib.optionalString stdenv.hostPlatform.isDarwin ''
      install_name_tool -change @loader_path/${so} \
        $out/lib/${so} \
        $out/bin/proton-mail-export-cli
    '';

  nativeInstallCheckInputs = [
    versionCheckHook
  ];
  versionCheckProgram = "${placeholder "out"}/bin/proton-mail-export-cli";
  doInstallCheck = true;

  meta = {
    description = "Export your Proton Mail emails as eml files";
    homepage = "https://github.com/ProtonMail/proton-mail-export";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.unix;
    maintainers = [ lib.maintainers.ryand56 ];
    mainProgram = "proton-mail-export-cli";
  };
})
