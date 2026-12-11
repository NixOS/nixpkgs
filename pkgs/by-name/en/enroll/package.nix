{
  rustPlatform,
  fetchFromGitHub,
  libcosmicAppHook,
  lib,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "enroll";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.2.12";
=======
<<<<<<< HEAD
  version = "1.2.12";
=======
  version = "1.2.13";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.2.13";
=======
  version = "1.2.12";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "cosmic-utils";
    repo = "enroll";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-DE0rqZV2YVl67cu+2oC14kk4iYm2y8IYjDgkOQzmJMo=";
  };
  cargoHash = "sha256-M89+ExOTtJ/BPywll6meNp487IQYkD20iUCze6Hfk9E=";
=======
<<<<<<< HEAD
    hash = "sha256-DE0rqZV2YVl67cu+2oC14kk4iYm2y8IYjDgkOQzmJMo=";
  };
  cargoHash = "sha256-M89+ExOTtJ/BPywll6meNp487IQYkD20iUCze6Hfk9E=";
=======
    hash = "sha256-/sTANgHesUJizgjIY7FR4IgwZo+Q9QWfeyvE9pHM+xI=";
  };
  cargoHash = "sha256-8mL+TwyCjn/SjUFO/LdbKr9N61q8UhfppDemw0f7tkk=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-/sTANgHesUJizgjIY7FR4IgwZo+Q9QWfeyvE9pHM+xI=";
  };
  cargoHash = "sha256-8mL+TwyCjn/SjUFO/LdbKr9N61q8UhfppDemw0f7tkk=";
=======
    hash = "sha256-DE0rqZV2YVl67cu+2oC14kk4iYm2y8IYjDgkOQzmJMo=";
  };
  cargoHash = "sha256-M89+ExOTtJ/BPywll6meNp487IQYkD20iUCze6Hfk9E=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  nativeBuildInputs = [ libcosmicAppHook ];

  # The justfile installs under a mismatched appid case; match the desktop file's Icon= instead.
  postInstall = ''
    install -Dm0644 resources/org.cosmic_utils.enroll.desktop -t $out/share/applications
    install -Dm0644 resources/org.cosmic_utils.enroll.metainfo.xml -t $out/share/metainfo
    install -Dm0644 resources/icons/hicolor/scalable/apps/enroll.svg \
      $out/share/icons/hicolor/scalable/apps/org.cosmic_utils.enroll.svg
  '';

  meta = {
    description = "Fingerprint enrollment for COSMIC";
    license = lib.licenses.mpl20;
    maintainers = with lib.maintainers; [ marcusramberg ];
    homepage = "https://github.com/cosmic-utils/enroll";
    changelog = "https://github.com/cosmic-utils/enroll/releases/tag/v${finalAttrs.version}";
    mainProgram = "cosmic-utils-enroll";
    platforms = lib.platforms.linux;
  };
})
