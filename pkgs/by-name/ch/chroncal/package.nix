{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
  versionCheckHook,
  writableTmpDirAsHomeHook,
  stdenv,
}:
buildGoModule (finalAttrs: {
  pname = "chroncal";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.17.6";
=======
<<<<<<< HEAD
  version = "0.17.6";
=======
  version = "0.17.8";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.17.8";
=======
  version = "0.17.6";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "DouglasdeMoura";
    repo = "chroncal";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-tgf1YJCSU85j0C1wffhXGj9tdahHphUo/IOM9uJ0JBs=";
  };

  vendorHash = "sha256-beevomokheCfqU4uyErIrHbzZfZbVSEsxe4XTJFA7IQ=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-8YRBuWeF5O6QUxKfYXppXMYLSwPkKUmMoaoB35Qzomk=";
  };

  vendorHash = "sha256-y7/ZKax9Uqj+/RR46nTTZD+nODysezysfPRFAI6gfGI=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    hash = "sha256-tgf1YJCSU85j0C1wffhXGj9tdahHphUo/IOM9uJ0JBs=";
  };

  vendorHash = "sha256-beevomokheCfqU4uyErIrHbzZfZbVSEsxe4XTJFA7IQ=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  nativeBuildInputs = [
    writableTmpDirAsHomeHook # multiple tests need a writable $HOME for the database
  ];

  ldflags = [
    "-X main.version=${finalAttrs.version}"
  ];

  doCheck = stdenv.hostPlatform.isLinux; # some tests need local networking and some doesn't use correctly writableTmpDirAsHomeHook

  doInstallCheck = true;

  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Terminal-first calendar, todo, and journal manager with iCalendar support and CalDAV sync";
    homepage = "https://github.com/DouglasdeMoura/chroncal";
    changelog = "https://github.com/DouglasdeMoura/chroncal/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    platforms = lib.platforms.unix;
    maintainers = with lib.maintainers; [ tomasrivera ];
    mainProgram = "chroncal";
  };
})
