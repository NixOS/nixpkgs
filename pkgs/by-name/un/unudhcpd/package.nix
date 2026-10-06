{
  lib,
  stdenv,
  fetchgit,
  coreutils,
  meson,
  ninja,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "unudhcpd";
  version = "0.5.0";

  __structuredAttrs = true;

  src = fetchgit {
    url = "https://gitlab.nura.eco/nura/unudhcpd";
    tag = "${finalAttrs.version}";
    hash = "sha256-trf12gSp0tHIKt1yJ1GwVAH7QZxhd4iZbgJFCAheJJg=";
  };

  postPatch = ''
    substituteInPlace meson.build \
      --replace-fail "version : '0.1'" "version : '${finalAttrs.version}'"

    substituteInPlace unudhcpd@.service \
      --replace-fail "/usr/bin/unudhcpd" "$out/bin/unudhcpd" \
      --replace-fail "/bin/kill" "${lib.getExe' coreutils "kill"}"
  '';

  nativeBuildInputs = [
    meson
    ninja
  ];

  strictDeps = true;

  doCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Extremely basic DHCP server that only issues one IP address";
    homepage = "https://gitlab.nura.eco/nura/unudhcpd";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ phodina ];
    platforms = lib.platforms.linux;
    mainProgram = "unudhcpd";
  };
})
