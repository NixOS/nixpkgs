{
  lib,
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "yggdrasil-jumper";
  version = "0.4.3";

  src = fetchFromGitHub {
    owner = "one-d-wide";
    repo = "yggdrasil-jumper";
    tag = "v${finalAttrs.version}";
    hash = "sha256-5Cy/q4pvu6VZcsL9MramLVtaPJN/Fvk21Z8awoWr0i4=";
  };

  cargoHash = "sha256-M8T7pGA/PZtOJymw2VrgCWcV3njuljpBi1K1yTatLnM=";

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Reduce latency of a connection over Yggdrasil Network";
    longDescription = ''
      An independent project that aims to transparently reduce latency
      of a connection over Yggdrasil network, utilizing NAT traversal to
      bypass intermediary nodes. It periodically probes for active sessions
      and automatically establishes direct peerings over internet with
      remote nodes running Yggdrasil-Jumper without requiring any firewall
      configuration or port mapping.
    '';
    homepage = "https://github.com/one-d-wide/yggdrasil-jumper";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ one-d-wide ];
  };
})
