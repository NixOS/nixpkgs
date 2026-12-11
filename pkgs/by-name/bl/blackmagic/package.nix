{
  stdenv,
  lib,
  fetchFromCodeberg,
  fetchFromGitHub,
<<<<<<< HEAD
<<<<<<< HEAD
  gcc-arm-embedded-13,
=======
<<<<<<< HEAD
  gcc-arm-embedded-13,
=======
  gcc-arm-embedded,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  gcc-arm-embedded,
=======
  gcc-arm-embedded-13,
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pkg-config,
  meson,
  ninja,
  hidapi,
  libftdi1,
  libusb1,
  libgpiod_1,
  versionCheckHook,
  udevCheckHook,
}:
let
  libopencm3Src = fetchFromCodeberg {
    owner = "blackmagic-debug";
    repo = "libopencm3";
<<<<<<< HEAD
<<<<<<< HEAD
    rev = "8a96a9d95a8e5c187a53652540b25a8f4d73a432";
    hash = "sha256-PylP95hpPeg3rqfelHW9qz+pi/qOP60RfvkurxbkWDs=";
=======
<<<<<<< HEAD
    rev = "8a96a9d95a8e5c187a53652540b25a8f4d73a432";
    hash = "sha256-PylP95hpPeg3rqfelHW9qz+pi/qOP60RfvkurxbkWDs=";
=======
    rev = "ca9de1f3e13976f94e7fa7fb69cf31d6d73b0589";
    hash = "sha256-36LOecpBNWBJmBFvCE7yDzrFNFinYBCynK6fN+GOHjY=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    rev = "ca9de1f3e13976f94e7fa7fb69cf31d6d73b0589";
    hash = "sha256-36LOecpBNWBJmBFvCE7yDzrFNFinYBCynK6fN+GOHjY=";
=======
    rev = "8a96a9d95a8e5c187a53652540b25a8f4d73a432";
    hash = "sha256-PylP95hpPeg3rqfelHW9qz+pi/qOP60RfvkurxbkWDs=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  ctxlinkWinc1500Src = fetchFromGitHub {
    owner = "sidprice";
    repo = "ctxlink_winc1500";
    rev = "debeab9516e33622439f727a68bddabcdf52c528";
    hash = "sha256-IWLIJu2XuwsnP8/2C9uj09EBU2VtwTke3XXbc3NyZt4=";
  };
in
stdenv.mkDerivation rec {
  pname = "blackmagic";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "2.0.0";
=======
<<<<<<< HEAD
  version = "2.0.0";
=======
  version = "2.1.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "2.1.0";
=======
  version = "2.0.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  # `git describe --always`
  firmwareVersion = "v${version}";

  src = fetchFromCodeberg {
    owner = "blackmagic-debug";
    repo = "blackmagic";
    rev = firmwareVersion;
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-JbPeN0seSkxV2uZ8BvsvjDUBMOyJu2BxqMgNkhLOiFI=";
  };

  nativeBuildInputs = [
    gcc-arm-embedded-13 # fails to build with 14
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-8wzwQma4A86AMHfrY+gOpN1itiwgvfpLaDYc3hY203s=";
  };

  nativeBuildInputs = [
    gcc-arm-embedded
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    hash = "sha256-JbPeN0seSkxV2uZ8BvsvjDUBMOyJu2BxqMgNkhLOiFI=";
  };

  nativeBuildInputs = [
    gcc-arm-embedded-13 # fails to build with 14
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    pkg-config
    meson
    ninja
    udevCheckHook
  ];

  buildInputs = [
    hidapi
    libftdi1
    libusb1
  ]
  ++ lib.optional stdenv.hostPlatform.isLinux libgpiod_1;

  strictDeps = true;

  postUnpack = ''
    mkdir -p $sourceRoot/deps/libopencm3
    cp -r ${libopencm3Src}/* $sourceRoot/deps/libopencm3/

    mkdir -p $sourceRoot/deps/winc1500
    cp -r ${ctxlinkWinc1500Src}/* $sourceRoot/deps/winc1500/
  '';

  buildPhase = ''
    runHook preBuild

    echo "Building host cli"
    meson compile -C .

    echo "Building probe firmware"
    pushd ..
    for cf in cross-file/*.ini; do
      target=$(basename "''${cf%.ini}")

      if [ "$target" = "arm-none-eabi" ]; then
        echo "Skipping arm-none-eabi target"
        continue
      fi

      echo "Building target: $target"
      mkdir -p "build/firmware/$target"
      meson setup "build/firmware/$target" --cross-file "$cf"
      meson compile -C "build/firmware/$target"
    done
    popd

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    echo "Installing host cli"
    install -Dm555 blackmagic $out/bin/blackmagic

    echo "Installing probe firmware"
    for targetDir in firmware/*; do
      target=$(basename "$targetDir")
      echo "Installing firmware for target: $target"
      for f in $targetDir/*.{bin,elf}; do
        install -Dm444 $f $out/firmware/$target/$(basename "$f")
      done
    done

    echo "Installing udev rules"
    install -Dm444 ../driver/99-blackmagic-plugdev.rules $out/lib/udev/rules.d/99-blackmagic-plugdev.rules

    runHook postInstall
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "--help";
  doInstallCheck = true;

  meta = {
    description = "In-application debugger for ARM Cortex microcontrollers";
    mainProgram = "blackmagic";
    longDescription = ''
      The Black Magic Probe is a modern, in-application debugging tool
      for embedded microprocessors. It allows you to see what is going
      on "inside" an application running on an embedded microprocessor
      while it executes.

      This package builds the firmware for all supported platforms,
      placing them in separate directories under the firmware
      directory.  It also places the FTDI version of the blackmagic
      executable in the bin directory.
    '';
    homepage = "https://codeberg.org/blackmagic-debug/blackmagic";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [
      pjones
      sorki
      karstx
    ];
    platforms = lib.platforms.unix;
  };
}
