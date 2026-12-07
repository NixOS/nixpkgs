{
  lib,
  stdenv,
  fetchFromGitHub,
  pkg-config,
  wayland-scanner,
  xxd,
  wayland,
  wayland-protocols,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "9oclock";
  version = "0.1.2";

  src = fetchFromGitHub {
    owner = "rcx2135";
    repo = "9oclock";
    tag = "v${finalAttrs.version}";
    hash = "sha256-w98JxQRshDAT4e/q1079BEk9YnZoS6T9uw7TrM4QoW8=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    pkg-config
    wayland-scanner
    xxd
  ];

  buildInputs = [
    wayland
    wayland-protocols
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 build/9oclock -t $out/bin
    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Xeyes clone for Wayland using the side-eye emoji";
    homepage = "https://github.com/rcx2135/9oclock";
    changelog = "https://github.com/rcx2135/9oclock/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ rcx2135 ];
    platforms = lib.platforms.linux;
    mainProgram = "9oclock";
  };
})
