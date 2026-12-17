{
  lib,
  buildGoModule,
  fetchFromGitHub,
  rustPlatform,
  cargo,
  rustc,
  makeWrapper,
  patchelf,
  freetype,
  fontconfig,
  harfbuzz,
  makeFontsConf,
  dejavu_fonts,
  kitty,
  versionCheckHook,
  nix-update-script,
}:

let
  # dlopened at runtime, so nothing records them in the rpath
  fontLibs = [
    freetype
    fontconfig
    harfbuzz
  ];
in
buildGoModule (finalAttrs: {
  pname = "pawbar";
  version = "0.1.2";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "nekorg";
    repo = "pawbar";
    tag = "v${finalAttrs.version}";
    hash = "sha256-sVkRc0xHou6vPYFei+Kxvg4en7EbW9r4ZTq3vfHaBEU=";
    fetchSubmodules = true;
  };

  vendorHash = "sha256-zgJQQPk+xSja1r3LvdcTFJF4GKM7TNqYyXFQy3d3SCI=";

  cargoRoot = "native/resvg";
  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs)
      pname
      version
      src
      cargoRoot
      ;
    hash = "sha256-RYk+iCtWJLG5oxWVXv8j1tXVWZW5nzvNxC+VBpk5BIY=";
  };

  overrideModAttrs = oa: {
    nativeBuildInputs = lib.subtractLists [ rustPlatform.cargoSetupHook ] oa.nativeBuildInputs;
    preBuild = "";
  };

  nativeBuildInputs = [
    rustPlatform.cargoSetupHook
    cargo
    rustc
    makeWrapper
    patchelf
  ];

  # the freestanding panel holder has no libc to back a stack protector
  hardeningDisable = [ "stackprotector" ];

  # its own module, built through the replace in go.mod
  excludedPackages = [ "vaxis" ];
  tags = [
    "kittyonly"
    "netgo"
  ];
  ldflags = [ "-X github.com/nekorg/pawbar/cmd.version=v${finalAttrs.version}" ];
  env.GOFLAGS = "-buildmode=pie";

  preBuild = ''
    make resvg hold
    export CGO_LDFLAGS="$PWD/native/resvg/target/release/libpawbar_resvg.a"
  '';

  preCheck = ''
    export LD_LIBRARY_PATH=${lib.makeLibraryPath fontLibs}
    export FONTCONFIG_FILE=${makeFontsConf { fontDirectories = [ dejavu_fonts ]; }}
  '';

  postInstall = ''
    install -Dm644 docs/examples/pawbar.yaml -t $out/share/doc/pawbar/examples
  '';

  # after fixup's rpath shrinking, which would drop the dlopened libs
  postFixup = ''
    patchelf --add-rpath ${lib.makeLibraryPath fontLibs} $out/bin/.pawbar-wrapped
  '';

  # a kitty already on PATH wins, nixpkgs' one is the fallback
  preFixup = ''
    wrapProgram $out/bin/pawbar --suffix PATH : ${lib.makeBinPath [ kitty ]}
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Status bar made of kitty windows";
    homepage = "https://github.com/nekorg/pawbar";
    changelog = "https://github.com/nekorg/pawbar/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ codelif ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
    mainProgram = "pawbar";
  };
})
