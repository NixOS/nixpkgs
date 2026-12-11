{
  lib,
  buildGoModule,
  fetchFromGitHub,
  pkg-config,
  flac,
  stdenv,
  alsa-lib,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  pname = "go-musicfox";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "5.2.1";
=======
<<<<<<< HEAD
  version = "5.2.1";
=======
  version = "5.3.2";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "5.3.2";
=======
  version = "5.2.1";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "go-musicfox";
    repo = "go-musicfox";
    rev = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-YGMHA7IRvReKO8PKlqKsMvWXsjDDq9Ym6WGWiSURORM=";
=======
<<<<<<< HEAD
    hash = "sha256-YGMHA7IRvReKO8PKlqKsMvWXsjDDq9Ym6WGWiSURORM=";
=======
    hash = "sha256-84LsnQd9SSXCV9dHJYJ8KutLJLmVi/a2/BkObNDexnw=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-84LsnQd9SSXCV9dHJYJ8KutLJLmVi/a2/BkObNDexnw=";
=======
    hash = "sha256-YGMHA7IRvReKO8PKlqKsMvWXsjDDq9Ym6WGWiSURORM=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  deleteVendor = true;

<<<<<<< HEAD
<<<<<<< HEAD
  vendorHash = "sha256-g7CzKiukHY4DrUKDMinpYmuhGE27g5QFVYgvXyaQsQ4=";
=======
<<<<<<< HEAD
  vendorHash = "sha256-g7CzKiukHY4DrUKDMinpYmuhGE27g5QFVYgvXyaQsQ4=";
=======
  vendorHash = "sha256-2rXjhMROXX3HqOvrCZqzSBj+tvBs5Wg+ZLijhoTmloc=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  vendorHash = "sha256-2rXjhMROXX3HqOvrCZqzSBj+tvBs5Wg+ZLijhoTmloc=";
=======
  vendorHash = "sha256-g7CzKiukHY4DrUKDMinpYmuhGE27g5QFVYgvXyaQsQ4=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  subPackages = [ "cmd/musicfox.go" ];

  ldflags = [
    "-s"
    "-w"
    "-X github.com/go-musicfox/go-musicfox/internal/types.AppVersion=${finalAttrs.version}"
  ];

  nativeBuildInputs = [
    pkg-config
  ];

  buildInputs = [
    flac
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    alsa-lib
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Terminal netease cloud music client written in Go";
    homepage = "https://github.com/anhoder/go-musicfox";
    license = lib.licenses.gpl3Plus;
    mainProgram = "musicfox";
    maintainers = with lib.maintainers; [
      zendo
      Ruixi-rebirth
      aleksana
    ];
  };
})
