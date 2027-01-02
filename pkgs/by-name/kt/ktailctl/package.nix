{
  cmake,
  fetchFromGitHub,
  fetchGoModules,
  git,
  go_1_27,
  lib,
  nix-update-script,
  nlohmann_json,
  stdenv,
  kdePackages,
  writableTmpDirAsHomeHook,
}:

let
  version = "0.23.1";

  src = fetchFromGitHub {
    owner = "f-koehler";
    repo = "KTailctl";
    tag = "v${version}";
    hash = "sha256-kW3T8MCIYUF75zjvXF3FEH9IOL6CQF5r7UMtpqeBuR4=";
  };

  goModules = fetchGoModules {
    pname = "ktailctl-go-wrapper";
    inherit src version;
    modRoot = "src/tailscale/wrapper";
    hash = "sha256-XfO1NUS9AIX02t+s150tHIC0N/NcOE7t4IVGmW2tdnc=";
  };
in
stdenv.mkDerivation {
  pname = "ktailctl";
  inherit version src goModules;

  postPatch = ''
    cp -r --reflink=auto ${goModules} src/tailscale/wrapper/vendor
  '';

  cmakeFlags = [
    # actually just disables Go vendoring updates
    "-DKTAILCTL_FLATPAK_BUILD=ON"
  ];

  nativeBuildInputs = with kdePackages; [
    cmake
    extra-cmake-modules
    git
    go_1_27
    wrapQtAppsHook
    writableTmpDirAsHomeHook
  ];

  buildInputs = with kdePackages; [
    kconfig
    kcoreaddons
    kdbusaddons
    kguiaddons
    ki18n
    kirigami
    kirigami-addons
    knotifications
    kwindowsystem
    nlohmann_json
    threadweaver
    qqc2-desktop-style
    qtbase
    qtdeclarative
    qtsvg
    qtwayland
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "GUI to monitor and manage Tailscale on your Linux desktop";
    changelog = "https://github.com/f-koehler/KTailctl/releases/tag/${src.tag}";
    homepage = "https://github.com/f-koehler/KTailctl";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ k900 ];
    mainProgram = "ktailctl";
    platforms = lib.platforms.unix;
  };
}
