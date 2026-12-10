{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  stdenv,
  alsa-lib,
  udev,
  libxkbcommon,
  wayland,
  libx11,
  libxcursor,
  libxi,
  libxrandr,
  nix-update-script,
  writeScript,
  runtimeShell,
}:

rustPlatform.buildRustPackage (
  finalAttrs:
  let
    # Kept in a separate derivation so the shebang, quoting, and `$@` survive.
    #
    # zzt-rust resolves its startup world from `zzt.cfg` (defaulting to `TOWN`)
    # in the working directory, so a bare `nix run` with neither present lands
    # on a blank board. Fall back to the bundled demo world in that case only,
    # preserving the upstream `zzt.cfg`/`TOWN.ZZT` precedence.
    launcher = writeScript "zzt-rust-launcher" ''
      #!${runtimeShell}
      if [ "$#" -eq 0 ] \
        && [ ! -e zzt.cfg ] && [ ! -e ZZT.CFG ] \
        && [ ! -e TOWN.ZZT ] && [ ! -e town.zzt ]; then
        set -- '@out@/share/zzt-rust/DEMO.ZZT'
      fi
      exec '@out@/bin/zzt-rust-unwrapped' "$@"
    '';
  in
  {
    pname = "zzt-rust";
    version = "1.0.2";

    __structuredAttrs = true;

    src = fetchFromGitHub {
      owner = "duhubz";
      repo = "zzt-rust";
      tag = "v${finalAttrs.version}";
      hash = "sha256-irxQfp6XRHveNxKtwbYoAIYu26bqGYLkYU1HmvKRuIo=";
    };

    cargoHash = "sha256-rZc3rKGr4bDbiJUBbwQ+725GihEBtTYQi+7tdzZxDtc=";

    nativeBuildInputs = [
      pkg-config
    ];

    buildInputs =
      lib.optionals stdenv.hostPlatform.isLinux [
        alsa-lib
        udev
      ]
      # bindgenHook supplies libclang for coreaudio-sys' bindgen on Darwin.
      ++ lib.optionals stdenv.hostPlatform.isDarwin [ rustPlatform.bindgenHook ];

    postInstall = ''
      mkdir -p "$out/share/zzt-rust"
      install -m644 assets/ZZT.DAT "$out/share/zzt-rust/ZZT.DAT"
      install -m644 reference/reconstruction-of-zzt/RES/DEMO.ZZT "$out/share/zzt-rust/DEMO.ZZT"
      install -m644 reference/reconstruction-of-zzt/DOC/*.HLP "$out/share/zzt-rust/"
    ''
    + lib.optionalString stdenv.hostPlatform.isLinux ''
      substituteInPlace packaging/linux/io.github.duhubz.zzt-rust.desktop \
        --replace-fail "/usr/share/zzt-rust" "$out/share/zzt-rust"
      install -Dm644 packaging/linux/io.github.duhubz.zzt-rust.desktop \
        "$out/share/applications/io.github.duhubz.zzt-rust.desktop"

      install -Dm644 packaging/linux/io.github.duhubz.zzt-rust.metainfo.xml \
        "$out/share/metainfo/io.github.duhubz.zzt-rust.metainfo.xml"
      install -Dm644 packaging/linux/io.github.duhubz.zzt-rust.svg \
        "$out/share/icons/hicolor/scalable/apps/io.github.duhubz.zzt-rust.svg"
      install -Dm644 packaging/linux/io.github.duhubz.zzt-rust.png \
        "$out/share/icons/hicolor/256x256/apps/io.github.duhubz.zzt-rust.png"
    '';

    postFixup =
      lib.optionalString stdenv.hostPlatform.isLinux ''
        patchelf --add-rpath "${
          lib.makeLibraryPath [
            libxkbcommon
            wayland
            libx11
            libxcursor
            libxi
            libxrandr
          ]
        }" "$out/bin/zzt-rust"
      ''
      + ''
        mv "$out/bin/zzt-rust" "$out/bin/zzt-rust-unwrapped"
        install -m755 ${launcher} "$out/bin/zzt-rust"
        substituteInPlace "$out/bin/zzt-rust" --replace-fail '@out@' "$out"
      '';

    passthru.updateScript = nix-update-script { };

    meta = {
      description = "Cross-platform Rust port of Tim Sweeney's 1991 DOS game ZZT 3.2";
      homepage = "https://github.com/duhubz/zzt-rust";
      license = lib.licenses.mit;
      maintainers = with lib.maintainers; [ duhubz ];
      mainProgram = "zzt-rust";
      platforms = lib.platforms.unix;
    };
  }
)
