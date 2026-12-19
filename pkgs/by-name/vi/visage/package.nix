{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  pam,
  dbus,
  openssl,
  onnxruntime,
  sqlite,
  nix-update-script,
  systemd,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "visage";
  version = "0.5.1";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "sovren-software";
    repo = "visage";
    tag = "v${finalAttrs.version}";
    hash = "sha256-GwbWeT+eoV/D2ZtVhO2RDqsk+rYgWiLNg0J9878pkf8=";
  };

  cargoHash = "sha256-cDLWhLrwReurPyo2K/8Uqc3sjSmEITfCoXM8lvzgNBg=";

  nativeBuildInputs = [
    pkg-config
    rustPlatform.bindgenHook
  ];

  buildInputs = [
    dbus
    onnxruntime
    openssl
    pam
    sqlite
  ];

  env = {
    OPENSSL_NO_VENDOR = "1";
    ORT_LIB_LOCATION = "${lib.getLib onnxruntime}/lib";
    ORT_PREFER_DYNAMIC_LINK = "1";
  };

  doCheck = true;
  cargoTestFlags = [
    "--workspace"
    "--no-fail-fast"
  ];

  postInstall = ''
    # PAM module (cdylib — not installed by cargo install).
    pam_so=$(find target -type f -path '*/release/libpam_visage.so' -print)
    n=$(printf '%s\n' "$pam_so" | grep -c .)
    if [ "$n" -ne 1 ]; then
      echo "expected exactly 1 libpam_visage.so under target/ (excluding deps/), found $n:" >&2
      printf '  %s\n' $pam_so >&2
      exit 1
    fi
    install -Dm755 "$pam_so" $out/lib/security/pam_visage.so

    # D-Bus system bus policy
    install -Dm644 packaging/dbus/org.freedesktop.Visage1.conf \
      $out/share/dbus-1/system.d/org.freedesktop.Visage1.conf

    # systemd units — patch paths to reference the Nix store
    install -Dm644 packaging/systemd/visaged.service \
      $out/lib/systemd/system/visaged.service
    substituteInPlace $out/lib/systemd/system/visaged.service \
      --replace-fail "/usr/bin/visaged" "$out/bin/visaged"

    install -Dm644 packaging/systemd/visage-resume.service \
      $out/lib/systemd/system/visage-resume.service
    substituteInPlace $out/lib/systemd/system/visage-resume.service \
      --replace-fail "/usr/bin/systemctl" "${lib.getExe' systemd "systemctl"}"
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Linux face authentication via PAM";
    longDescription = ''
      Visage is a Linux face authentication daemon using standard Linux-PAM.
      It runs as a persistent daemon, uses SCRFD face detection and ArcFace
      recognition via ONNX Runtime, and supports IR cameras and IR emitter
      control. It can authenticate sudo, login, and any PAM-gated service.
    '';
    homepage = "https://github.com/sovren-software/visage";
    changelog = "https://github.com/sovren-software/visage/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ rachalaraj ];
    mainProgram = "visage";
    platforms = lib.platforms.linux;
  };
})
