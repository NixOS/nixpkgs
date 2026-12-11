{
  lib,
  stdenv,
  fetchFromGitHub,
  fontconfig,
  installShellFiles,
  callPackage,
  libgit2,
  libGL,
  libx11,
  libxcb,
  libxkbcommon,
  ncurses,
  nixosTests,
  openssl,
  perl,
  pkg-config,
  python3,
  runCommand,
  rustPlatform,
  sqlite,
  vulkan-loader,
  wayland,
  wezterm,
  libxcb-util,
  libxcb-image,
  libxcb-keysyms,
  libxcb-wm,
  zlib,
  zstd,
  rcodesign,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "wezterm";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0-unstable-2026-11-29";
=======
<<<<<<< HEAD
  version = "0-unstable-2026-11-29";
=======
  version = "0-unstable-2026-12-10";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0-unstable-2026-12-10";
=======
  version = "0-unstable-2026-11-29";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "wezterm";
    repo = "wezterm";
<<<<<<< HEAD
<<<<<<< HEAD
    rev = "b65608c35ff43c8cc746945b48f1f6d96472e116";
    fetchSubmodules = true;
    hash = "sha256-gqYb6YzQ2v9q0HoiRk7Oz7dBGwox3LdKCdZz1CGrq6g=";
=======
<<<<<<< HEAD
    rev = "b65608c35ff43c8cc746945b48f1f6d96472e116";
    fetchSubmodules = true;
    hash = "sha256-gqYb6YzQ2v9q0HoiRk7Oz7dBGwox3LdKCdZz1CGrq6g=";
=======
    rev = "01821526971234923bc13a67bb3296556b56260f";
    fetchSubmodules = true;
    hash = "sha256-l+Hlq02ut9G3vs2cVncDLbFSPFcXhiBMMQoz3u6Yrbo=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    rev = "01821526971234923bc13a67bb3296556b56260f";
    fetchSubmodules = true;
    hash = "sha256-l+Hlq02ut9G3vs2cVncDLbFSPFcXhiBMMQoz3u6Yrbo=";
=======
    rev = "b65608c35ff43c8cc746945b48f1f6d96472e116";
    fetchSubmodules = true;
    hash = "sha256-gqYb6YzQ2v9q0HoiRk7Oz7dBGwox3LdKCdZz1CGrq6g=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  postPatch = ''
    echo ${finalAttrs.version} > .tag

    # hash does not work well with NixOS
    substituteInPlace assets/shell-integration/wezterm.sh \
      --replace-fail 'hash wezterm 2>/dev/null' 'command type -P wezterm &>/dev/null' \
      --replace-fail 'hash base64 2>/dev/null' 'command type -P base64 &>/dev/null' \
      --replace-fail 'hash hostname 2>/dev/null' 'command type -P hostname &>/dev/null' \
      --replace-fail 'hash hostnamectl 2>/dev/null' 'command type -P hostnamectl &>/dev/null'
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    # many tests fail with: No such file or directory
    rm -r wezterm-ssh/tests
  '';

  # dep: syntax causes build failures in rare cases
  # https://github.com/rust-secure-code/cargo-auditable/issues/124
  # https://github.com/wezterm/wezterm/blob/main/nix/flake.nix#L134
  auditable = false;

  cargoHash = "sha256-OGJWS4itQIS4zVte7He4LavcveDu1Iig6XMtNUkoN2w=";

  nativeBuildInputs = [
    installShellFiles
    ncurses # tic for terminfo
    pkg-config
    python3
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    perl
    rcodesign
  ];

  buildInputs = [
    fontconfig
    libgit2
    openssl
    sqlite
    zlib
    zstd
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    libx11
    libxcb
    libxkbcommon
    wayland
    libxcb-util
    libxcb-image
    libxcb-keysyms
    libxcb-wm # contains xcb-ewmh among others
  ];

  buildFeatures = [ "distro-defaults" ];

  postInstall = ''
    mkdir -p $out/nix-support
    echo "${finalAttrs.passthru.terminfo}" >> $out/nix-support/propagated-user-env-packages

    install -Dm644 assets/icon/terminal.png $out/share/icons/hicolor/128x128/apps/org.wezfurlong.wezterm.png
    install -Dm644 assets/wezterm.desktop $out/share/applications/org.wezfurlong.wezterm.desktop
    install -Dm644 assets/wezterm.appdata.xml $out/share/metainfo/org.wezfurlong.wezterm.appdata.xml

    install -Dm644 assets/shell-integration/wezterm.sh -t $out/etc/profile.d
    installShellCompletion --cmd wezterm \
      --bash assets/shell-completion/bash \
      --fish assets/shell-completion/fish \
      --zsh assets/shell-completion/zsh

    install -Dm644 assets/wezterm-nautilus.py -t $out/share/nautilus-python/extensions
  '';

  preFixup =
    lib.optionalString stdenv.hostPlatform.isLinux ''
      patchelf \
        --add-needed "${libGL}/lib/libEGL.so.1" \
        --add-needed "${vulkan-loader}/lib/libvulkan.so.1" \
        $out/bin/wezterm-gui
    ''
    + lib.optionalString stdenv.hostPlatform.isDarwin ''
      mkdir -p "$out/Applications"
      OUT_APP="$out/Applications/WezTerm.app"
      cp -r assets/macos/WezTerm.app "$OUT_APP"
      rm $OUT_APP/*.dylib
      # macos codesigning requires a specific directory structure
      # see also: https://github.com/wezterm/wezterm/blob/76b606ec597a3c0263fa60321548637451c0a547/ci/deploy.sh#L31
      mkdir -p $OUT_APP/Contents/{MacOS,Resources}
      cp -r assets/shell-integration/* $OUT_APP/Contents/Resources/
      # https://github.com/wezterm/wezterm/pull/6886
      # macOS will only recognize our application bundle
      # if the binaries are inside of it. Move them there
      # and create symbolic links for them in bin/.
      mv $out/bin/{wezterm,wezterm-mux-server,wezterm-gui,strip-ansi-escapes} $OUT_APP/Contents/MacOS/
      ln -s $OUT_APP/Contents/MacOS/{wezterm,wezterm-mux-server,wezterm-gui,strip-ansi-escapes} $out/bin
    '';

  # notifications require that the app bundle be codesigned (beyond the linker-signing that happens automatically for the executable)
  postFixup = lib.optionalString stdenv.hostPlatform.isDarwin "rcodesign sign $out/Applications/WezTerm.app";

  passthru = {
    # the headless variant is useful when deploying wezterm's mux server on remote severs
    headless = callPackage ./headless.nix { };

    terminfo =
      runCommand "wezterm-terminfo"
        {
          nativeBuildInputs = [ ncurses ];
        }
        ''
          mkdir -p $out/share/terminfo $out/nix-support
          tic -x -o $out/share/terminfo ${finalAttrs.src}/termwiz/data/wezterm.terminfo
        '';

    tests = {
      all-terminfo = nixosTests.allTerminfo;
      # the test is commented out in nixos/tests/terminal-emulators.nix
      #terminal-emulators = nixosTests.terminal-emulators.wezterm;
    };

    updateScript = ./update.sh;
  };

  meta = {
    description = "GPU-accelerated cross-platform terminal emulator and multiplexer written by @wez and implemented in Rust";
    homepage = "https://wezterm.org";
    license = lib.licenses.mit;
    mainProgram = "wezterm";
    maintainers = with lib.maintainers; [
      SuperSandro2000
      yvnth
    ];
  };
})
