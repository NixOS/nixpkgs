{
  lib,
  fetchFromGitHub,
  bubblewrap,
  buildGoModule,
  kdePackages,
  libnotify,
  makeWrapper,
  nix-update-script,
  zenity,

  # The sandbox disallows all UDP networking without an option to allow it.
  # Set this option to true to allow UDP unconditionally.
  allowUDP ? false,
  withKdialog ? false,
}:

buildGoModule (finalAttrs: {
  pname = "oh-my-agentic-coder";
  version = "0.18.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "TNG";
    repo = "oh-my-agentic-coder";
    tag = "v${finalAttrs.version}";
    hash = "sha256-GkuCRlLaR3xxzS3AGYV0TlY5wEw5IIOJ6Bo8SeKGA3U=";
  };

  vendorHash = "sha256-n9hakGXsebo0Wo4FZGsMMKVTuCFE3r8XbcMjKvqHkY0=";

  patches = [
    ./allow-nix-store.patch
  ];

  # By default the sandbox allows /bin, /sbin, etc.
  # For Nix it makes sense to allow reading the store directory.
  # For NixOS allowing /run/current-system is also useful.
  postPatch = ''
    substituteInPlace internal/sandboxprofile/baseline.go \
      --replace-fail 'Read: []string{' 'Read: []string{ "${builtins.storeDir}", "/run/current-system", '
  ''
  + lib.optionalString allowUDP ''
    substituteInPlace internal/sandboxrun/stage2_linux.go \
      --replace-fail 'if err := applyDatagramSeccomp(); err != nil {' 'if err := 0; false {';
  '';

  nativeBuildInputs = [
    makeWrapper
  ];

  # checks require network and at least these binaries:
  # coreutils curl git jq python3
  doCheck = false;

  ldflags = [
    "-s"
    "-w"
    "-X"
    "main.Version=${finalAttrs.version}"
  ];

  postInstall = ''
    wrapProgram $out/bin/omac \
      --prefix PATH : "${
        lib.makeBinPath (
          [
            bubblewrap
            libnotify
          ]
          ++ lib.optionals withKdialog [
            kdePackages.kdialog
          ]
          ++ lib.optionals (!withKdialog) [
            zenity
          ]
        )
      }"
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Harness-agnostic coding agent sandbox built on seatbelt/bubblewrap/landlock";
    homepage = "https://github.com/TNG/oh-my-agentic-coder";
    changelog = "https://github.com/TNG/oh-my-agentic-coder/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ fliegendewurst ];
    mainProgram = "omac";
  };
})
