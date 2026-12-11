{
  fetchFromGitHub,
  icu,
  lib,
  buildGoModule,
}:

buildGoModule (finalAttrs: {
  pname = "dolt";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "2.7.8";
=======
<<<<<<< HEAD
  version = "2.7.8";
=======
  version = "2.8.3";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "2.8.3";
=======
  version = "2.7.8";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "dolthub";
    repo = "dolt";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-K/qutUTbCidXS3JyZnBvMq63uQ/vTHcyBYag050BBI8=";
=======
<<<<<<< HEAD
    hash = "sha256-K/qutUTbCidXS3JyZnBvMq63uQ/vTHcyBYag050BBI8=";
=======
    hash = "sha256-H4zkLDHBYE//cbzH1m2fpbuNA8CLYv6lSxmSXgQaRcs=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-H4zkLDHBYE//cbzH1m2fpbuNA8CLYv6lSxmSXgQaRcs=";
=======
    hash = "sha256-K/qutUTbCidXS3JyZnBvMq63uQ/vTHcyBYag050BBI8=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  modRoot = "./go";
  subPackages = [ "cmd/dolt" ];
<<<<<<< HEAD
<<<<<<< HEAD
  vendorHash = "sha256-GAdbOZ8MWr6sCrT1qQtE4/dR2tM1+Snes8Tag32hrMI=";
=======
<<<<<<< HEAD
  vendorHash = "sha256-GAdbOZ8MWr6sCrT1qQtE4/dR2tM1+Snes8Tag32hrMI=";
=======
  vendorHash = "sha256-41XizsGWF9ljENjlweh/X2IcD0QylNxAyRKk68ctT+Q=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  vendorHash = "sha256-41XizsGWF9ljENjlweh/X2IcD0QylNxAyRKk68ctT+Q=";
=======
  vendorHash = "sha256-GAdbOZ8MWr6sCrT1qQtE4/dR2tM1+Snes8Tag32hrMI=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  proxyVendor = true;
  doCheck = false;

  buildInputs = [ icu ];

  meta = {
    description = "Relational database with version control and CLI a-la Git";
    mainProgram = "dolt";
    homepage = "https://github.com/dolthub/dolt";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ miniharinn ];
  };
})
