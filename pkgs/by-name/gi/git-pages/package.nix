{
  lib,
  stdenv,
  buildGoModule,
<<<<<<< HEAD
<<<<<<< HEAD
  fetchgit,
=======
<<<<<<< HEAD
  fetchgit,
=======
  fetchFromCodeberg,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  fetchFromCodeberg,
=======
  fetchgit,
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  nix-update-script,
  versionCheckHook,
  formats,
  coreutils,
  nixosTests,
}:

buildGoModule (finalAttrs: {
  pname = "git-pages";
  version = "0.10.2";
  __structuredAttrs = true;

<<<<<<< HEAD
<<<<<<< HEAD
  # fetchFromCodeberg tries to download tar.gz from codeberg and times out frequently
  src = fetchgit {
    url = "https://codeberg.org/git-pages/git-pages.git";
=======
<<<<<<< HEAD
  # fetchFromCodeberg tries to download tar.gz from codeberg and times out frequently
  src = fetchgit {
    url = "https://codeberg.org/git-pages/git-pages.git";
=======
  src = fetchFromCodeberg {
    owner = "git-pages";
    repo = "git-pages";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  src = fetchFromCodeberg {
    owner = "git-pages";
    repo = "git-pages";
=======
  # fetchFromCodeberg tries to download tar.gz from codeberg and times out frequently
  src = fetchgit {
    url = "https://codeberg.org/git-pages/git-pages.git";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    tag = "v${finalAttrs.version}";
    hash = "sha256-01X3Dc77Ge5njLIn8l24mq6MW3vp0P8SMo17R1P1g2E=";
  };

  subPackages = [ "." ];

  vendorHash = "sha256-VlagZykL6DhOXe55y98iweNk3VShzzhdXonHdQAETb8=";

  ldflags = [
    "-s"
    "-X main.versionOverride=${finalAttrs.src.tag}"
  ];

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "-version";

  passthru = {
    tests = lib.optionalAttrs (!stdenv.hostPlatform.isDarwin) {
      inherit (nixosTests) git-pages-modular;
    };
    updateScript = nix-update-script { };
    services.default = {
      imports = [
        (lib.modules.importApply ./service.nix { inherit formats coreutils; })
      ];
      git-pages.package = finalAttrs.finalPackage;
    };
  };

  meta = {
    description = "Scalable static site server for Git forges (like GitHub Pages or Netlify";
    homepage = "https://codeberg.org/git-pages/git-pages";
    changelog = "https://codeberg.org/git-pages/git-pages/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.bsd0;
    maintainers = with lib.maintainers; [
      drupol
      phanirithvij
    ];
    mainProgram = "git-pages";
  };
})
