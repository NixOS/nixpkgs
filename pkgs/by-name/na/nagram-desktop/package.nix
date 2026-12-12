{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchpatch2,
  rustPlatform,
  cargo,
  rustc,
  nix-update-script,
  telegram-desktop,
  wallet-engine,
  withWebkit ? true,
}:

let
  # FIXME: drop once pkgs.wallet-engine updates wallet-engine.patch for tdesktop >= 7.4.6
  wallet-engine' = wallet-engine.overrideAttrs {
    patches = [
      (fetchpatch2 {
        url = "https://github.com/desktop-app/patches/raw/8a28b8433af70771c3d101c776ad837a94bd47ec/wallet-engine.patch";
        hash = "sha256-1fou+1q4sBqdYSFGH+A8XXi6H0oZfJb7k9F4bR47iJw=";
      })
    ];
  };
in
(telegram-desktop.override {
  pname = "nagram-desktop";
  inherit withWebkit;
  unwrapped =
    (telegram-desktop.unwrapped.override { wallet-engine = wallet-engine'; }).overrideAttrs
      (
        finalAttrs: previousAttrs: {
          pname = "nagram-desktop-unwrapped";
          version = "7.4.6.1";

          src = fetchFromGitHub {
            owner = "NextAlone";
            repo = "Nagram-Qt";
            tag = "v${finalAttrs.version}";
            hash = "sha256-bbr5650UKTytmSmziW9MEcWBjopwQanbmTX4nnh7lUA=";
            fetchSubmodules = true;
          };

          # FIXME: drop Cargo setup once telegram-desktop.unwrapped supports the Rust widget helper (tdesktop >= 7.4.6)
          cargoRoot = "Telegram/ThirdParty/twidget/rust";

          cargoDeps = rustPlatform.fetchCargoVendor {
            inherit (finalAttrs)
              pname
              version
              src
              cargoRoot
              ;
            hash = "sha256-NAjFvRuwebJ3sWVNhnEfyzBa3i8MTFG3lHJ7f3Keqb4=";
          };

          nativeBuildInputs = (previousAttrs.nativeBuildInputs or [ ]) ++ [
            rustPlatform.cargoSetupHook
            cargo
            rustc
          ];

          # FIXME: drop once telegram-desktop.unwrapped quotes mainProgram in its Darwin installPhase
          installPhase = lib.optionalString stdenv.hostPlatform.isDarwin ''
            runHook preInstall

            mkdir -p $out/Applications
            cp -r "${finalAttrs.meta.mainProgram}.app" $out/Applications
            ln -sr "$out/Applications/${finalAttrs.meta.mainProgram}.app/Contents/MacOS" $out/bin

            runHook postInstall
          '';

          passthru = previousAttrs.passthru // {
            updateScript = nix-update-script { };
          };

          meta = previousAttrs.meta // {
            mainProgram = if stdenv.hostPlatform.isDarwin then "Nagram Desktop" else "Nagram";
            description = "Independent Telegram desktop client based on Telegram Desktop";
            longDescription = ''
              Nagram Desktop (Nagram-Qt) is an independent desktop client for
              Telegram built with Qt and based on Telegram Desktop, offering
              additional customization and enhancements.
            '';
            homepage = "https://github.com/NextAlone/Nagram-Qt";
            changelog = "https://github.com/NextAlone/Nagram-Qt/releases/tag/v${finalAttrs.version}";
            maintainers = with lib.maintainers; [
              ShellWen
            ];
          };
        }
      );
}).overrideAttrs
  (previousAttrs: {
    # FIXME: drop once telegram-desktop enables strictDeps and __structuredAttrs
    strictDeps = true;
    __structuredAttrs = true;

    # FIXME: avoid wrapping libexec/TelegramDesktop/TelegramWidgetHelper (sandboxed, non-Qt); drop once handled by telegram-desktop
    dontWrapQtApps = true;

    postFixup =
      (previousAttrs.postFixup or "")
      + lib.optionalString stdenv.hostPlatform.isLinux ''
        wrapQtApp "$out/bin/Nagram"
      '';
  })
