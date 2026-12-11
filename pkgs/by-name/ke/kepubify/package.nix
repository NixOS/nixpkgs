{
  lib,
  fetchFromGitHub,
  buildGoModule,
  versionCheckHook,
}:

buildGoModule (finalAttrs: {
  pname = "kepubify";
  version = "5.1.0";

  src = fetchFromGitHub {
    owner = "pgaskin";
    repo = "kepubify";
    rev = "v${finalAttrs.version}";
    hash = "sha256-Xqf774GNMi/WkTLUS8mWUP0yuhcAF31+4bknQBVlPfw=";
  };

  vendorHash = "sha256-M4mZJmh+qVTJyoHSpNgjBJFwQhQf+w3/hZ8N/Ebe8gU=";

  ldflags = [
    "-s"
    "-w"
    "-X github.com/pgaskin/kepubify/v${lib.versions.major finalAttrs.version}/internal.Version=${finalAttrs.version}"
  ];

  subPackages = [ "." ];

  nativeCheckInputs = [ versionCheckHook ];

  doInstallCheck = true;

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  __structuredAttrs = true;

>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  __structuredAttrs = true;

=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  meta = {
    description = "EPUB to KEPUB converter";
    homepage = "https://pgaskin.net/kepubify";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ zowoq ];
    mainProgram = "kepubify";
  };
})
