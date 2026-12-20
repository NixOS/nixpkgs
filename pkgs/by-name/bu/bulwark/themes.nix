{
  lib,
  stdenvNoCC,
  buildNpmPackage,
  fetchFromGitHub,
  fetchzip,
  nix-update,
  nix-update-script,
  writeShellScript,
  curl,
  jq,
  coreutils,
}:
let
  mkBulwarkTheme =
    f:
    let
      fromSource = !((lib.fix f).src ? extension && (lib.fix f).src.extension == "zip");
    in
    stdenvNoCC.mkDerivation (
      finalAttrs:
      let
        attrs = f finalAttrs;
      in
      attrs
      // rec {
        themeName = lib.removePrefix "bulwark-theme-" attrs.pname;

        strictDeps = true;

        installPhase = ''
          runHook preInstall

          install -Dm644 -t $out manifest.json theme.css
          if [ -f "skin.css" ]; then
            install -Dm644 -t $out skin.css
          fi

          runHook postInstall
        '';

        # nix-update cannot discover versions on the extension store, so ask
        # its API for the latest one and let nix-update fix the hashes.
        passthru.updateScript =
          if fromSource then
            nix-update-script { }
          else
            writeShellScript "update-${attrs.pname}" ''
              set -euo pipefail
              version=$(${lib.getExe curl} -sSf https://extensions.bulwarkmail.org/api/v1/extension/${themeName} \
                | ${lib.getExe jq} -r '.data.versions[].version' \
                | ${coreutils}/bin/sort -V | ${coreutils}/bin/tail -n1)
              exec ${lib.getExe nix-update} bulwark-themes.${themeName} --version="$version"
            '';
      }
    );
in
{

  inherit mkBulwarkTheme;

  ayu = mkBulwarkTheme (finalAttrs: {
    pname = "bulwark-theme-ayu";
    version = "1.0.1";
    src = fetchFromGitHub {
      owner = "bulwarkmail";
      repo = "themes";
      tag = "ayu@${finalAttrs.version}";
      hash = "sha256-PNv2W6MB9JYOXDGWcBZO2Au3mqCNuDrFKZ8zbi2sMCc=";
    };
    sourceRoot = "${finalAttrs.src.name}/ayu";
    meta = {
      description = "Crisp Ayu Light with warm tangerine accents and twilight slate Ayu Mirage with golden amber in dark mode";
      homepage = "https://extensions.bulwarkmail.org/extension/ayu";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  bolt = mkBulwarkTheme (finalAttrs: {
    pname = "bulwark-theme-bolt";
    version = "2.0.3";
    src = fetchFromGitHub {
      owner = "bulwarkmail";
      repo = "themes";
      tag = "bolt@${finalAttrs.version}";
      hash = "sha256-FK6o2KL7k59jsX0YkpbsUZZ7ofRW3GgMAhr5T0+l/H4=";
    };
    sourceRoot = "${finalAttrs.src.name}/bolt";
    meta = {
      description = "Makes Bulwark look like the Thunderbird desktop app";
      homepage = "https://extensions.bulwarkmail.org/extension/bolt";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  catppuccin = mkBulwarkTheme (finalAttrs: {
    pname = "bulwark-theme-catppuccin";
    version = "1.0.0";
    src = fetchFromGitHub {
      owner = "bulwarkmail";
      repo = "themes";
      tag = "catppuccin@${finalAttrs.version}";
      hash = "sha256-9Ululig79pPffMs47xFxugmnp7npZF0waTzaUG3fNrs=";
    };
    sourceRoot = "${finalAttrs.src.name}/catppuccin";
    meta = {
      description = "Soft pastels from the Catppuccin palette: Latte in light mode, Mocha in dark mode";
      homepage = "https://extensions.bulwarkmail.org/extension/catppuccin";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  cupertino = mkBulwarkTheme (finalAttrs: {
    pname = "bulwark-theme-cupertino";
    version = "1.0.1";
    src = fetchFromGitHub {
      owner = "bulwarkmail";
      repo = "themes";
      tag = "cupertino@${finalAttrs.version}";
      hash = "sha256-PNv2W6MB9JYOXDGWcBZO2Au3mqCNuDrFKZ8zbi2sMCc=";
    };
    sourceRoot = "${finalAttrs.src.name}/cupertino";
    meta = {
      description = "A macOS Tahoe Apple Mail-like look and arrangement";
      homepage = "https://extensions.bulwarkmail.org/extension/cupertino";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  dracula = mkBulwarkTheme (finalAttrs: {
    pname = "bulwark-theme-dracula";
    version = "1.0.1";
    src = fetchFromGitHub {
      owner = "bulwarkmail";
      repo = "themes";
      tag = "dracula@${finalAttrs.version}";
      hash = "sha256-PNv2W6MB9JYOXDGWcBZO2Au3mqCNuDrFKZ8zbi2sMCc=";
    };
    sourceRoot = "${finalAttrs.src.name}/dracula";
    meta = {
      description = "High-contrast charcoal and purple from the Dracula Classic palette in dark mode, paired with the Alucard palette in light mode";
      homepage = "https://extensions.bulwarkmail.org/extension/dracula";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  everforest = mkBulwarkTheme (finalAttrs: {
    pname = "bulwark-theme-everforest";
    version = "1.0.1";
    src = fetchFromGitHub {
      owner = "bulwarkmail";
      repo = "themes";
      tag = "everforest@${finalAttrs.version}";
      hash = "sha256-PNv2W6MB9JYOXDGWcBZO2Au3mqCNuDrFKZ8zbi2sMCc=";
    };
    sourceRoot = "${finalAttrs.src.name}/everforest";
    meta = {
      description = "Soft botanical forest greens and warm cream paper from the Everforest Medium palette, tuned for low eye strain in light and dark";
      homepage = "https://extensions.bulwarkmail.org/extension/everforest";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  flexoki = mkBulwarkTheme (finalAttrs: {
    pname = "bulwark-theme-flexoki";
    version = "1.0.1";
    src = fetchFromGitHub {
      owner = "bulwarkmail";
      repo = "themes";
      tag = "flexoki@${finalAttrs.version}";
      hash = "sha256-PNv2W6MB9JYOXDGWcBZO2Au3mqCNuDrFKZ8zbi2sMCc=";
    };
    sourceRoot = "${finalAttrs.src.name}/flexoki";
    meta = {
      description = "Inky warm paper in light mode and deep obsidian ink in dark mode from Steph Ango's Flexoki palette";
      homepage = "https://extensions.bulwarkmail.org/extension/flexoki";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  github = mkBulwarkTheme (finalAttrs: {
    pname = "bulwark-theme-github";
    version = "1.0.1";
    src = fetchFromGitHub {
      owner = "bulwarkmail";
      repo = "themes";
      tag = "github@${finalAttrs.version}";
      hash = "sha256-PNv2W6MB9JYOXDGWcBZO2Au3mqCNuDrFKZ8zbi2sMCc=";
    };
    sourceRoot = "${finalAttrs.src.name}/github";
    meta = {
      description = "Clean Primer light and deep charcoal dark surfaces with crisp borders and familiar GitHub blue accents";
      homepage = "https://extensions.bulwarkmail.org/extension/github";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  gruvbox = mkBulwarkTheme (finalAttrs: {
    pname = "bulwark-theme-gruvbox";
    version = "1.0.1";
    src = fetchFromGitHub {
      owner = "bulwarkmail";
      repo = "themes";
      tag = "gruvbox@${finalAttrs.version}";
      hash = "sha256-PNv2W6MB9JYOXDGWcBZO2Au3mqCNuDrFKZ8zbi2sMCc=";
    };
    sourceRoot = "${finalAttrs.src.name}/gruvbox";
    meta = {
      description = "Warm retro parchment and espresso from the Gruvbox Medium palette, in light and dark, with burnt orange accents";
      homepage = "https://extensions.bulwarkmail.org/extension/gruvbox";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  horizon = mkBulwarkTheme (finalAttrs: {
    pname = "bulwark-theme-horizon";
    version = "1.0.1";
    src = fetchFromGitHub {
      owner = "bulwarkmail";
      repo = "themes";
      tag = "horizon@${finalAttrs.version}";
      hash = "sha256-PNv2W6MB9JYOXDGWcBZO2Au3mqCNuDrFKZ8zbi2sMCc=";
    };
    sourceRoot = "${finalAttrs.src.name}/horizon";
    meta = {
      description = "Warm sunset coral on deep dusk plum in dark mode, paired with soft blush-paper Horizon Light";
      homepage = "https://extensions.bulwarkmail.org/extension/horizon";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  kanagawa = mkBulwarkTheme (finalAttrs: {
    pname = "bulwark-theme-kanagawa";
    version = "1.0.1";
    src = fetchFromGitHub {
      owner = "bulwarkmail";
      repo = "themes";
      tag = "kanagawa@${finalAttrs.version}";
      hash = "sha256-PNv2W6MB9JYOXDGWcBZO2Au3mqCNuDrFKZ8zbi2sMCc=";
    };
    sourceRoot = "${finalAttrs.src.name}/kanagawa";
    meta = {
      description = "Sumi ink and wave blue from Kanagawa Wave in dark mode, paired with warm Lotus wash-paper in light mode";
      homepage = "https://extensions.bulwarkmail.org/extension/kanagawa";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  material = mkBulwarkTheme (finalAttrs: {
    pname = "bulwark-theme-material";
    version = "1.0.1";
    src = fetchFromGitHub {
      owner = "bulwarkmail";
      repo = "themes";
      tag = "material@${finalAttrs.version}";
      hash = "sha256-PNv2W6MB9JYOXDGWcBZO2Au3mqCNuDrFKZ8zbi2sMCc=";
    };
    sourceRoot = "${finalAttrs.src.name}/material";
    meta = {
      description = "Material Design 3 tonal surfaces, stadium pill navigation indicators, rounded containers and calm sapphire accents in light and dark";
      homepage = "https://extensions.bulwarkmail.org/extension/material";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  monokai = mkBulwarkTheme (finalAttrs: {
    pname = "bulwark-theme-monokai";
    version = "1.0.1";
    src = fetchFromGitHub {
      owner = "bulwarkmail";
      repo = "themes";
      tag = "monokai@${finalAttrs.version}";
      hash = "sha256-PNv2W6MB9JYOXDGWcBZO2Au3mqCNuDrFKZ8zbi2sMCc=";
    };
    sourceRoot = "${finalAttrs.src.name}/monokai";
    meta = {
      description = "Warm charcoal Monokai Pro dark mode with signature magenta, amber and lime accents, paired with a warm ivory light mode";
      homepage = "https://extensions.bulwarkmail.org/extension/monokai";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  nord = mkBulwarkTheme (finalAttrs: {
    pname = "bulwark-theme-nord";
    version = "1.0.0";
    src = fetchFromGitHub {
      owner = "bulwarkmail";
      repo = "themes";
      tag = "nord@${finalAttrs.version}";
      hash = "sha256-9Ululig79pPffMs47xFxugmnp7npZF0waTzaUG3fNrs=";
    };
    sourceRoot = "${finalAttrs.src.name}/nord";
    meta = {
      description = "Cool arctic blues and greys from the Nord palette, in light and dark";
      homepage = "https://extensions.bulwarkmail.org/extension/nord";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  one-dark = mkBulwarkTheme (finalAttrs: {
    pname = "bulwark-theme-one-dark";
    version = "1.0.2";
    src = fetchFromGitHub {
      owner = "bulwarkmail";
      repo = "themes";
      tag = "one-dark@${finalAttrs.version}";
      hash = "sha256-xhN94Qj0sMY20BjMS2ZXEamYYiQVUrsVe5VNqulawSE=";
    };
    sourceRoot = "${finalAttrs.src.name}/one-dark";
    meta = {
      description = "Atom’s classic slate dark palette with crisp One Light for daytime reading and vivid blue accents";
      homepage = "https://extensions.bulwarkmail.org/extension/one-dark";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  palenight = mkBulwarkTheme (finalAttrs: {
    pname = "bulwark-theme-palenight";
    version = "1.0.2";
    src = fetchFromGitHub {
      owner = "bulwarkmail";
      repo = "themes";
      tag = "palenight@${finalAttrs.version}";
      hash = "sha256-xhN94Qj0sMY20BjMS2ZXEamYYiQVUrsVe5VNqulawSE=";
    };
    sourceRoot = "${finalAttrs.src.name}/palenight";
    meta = {
      description = "Twilight indigo Material Palenight in dark mode paired with crisp Material Lighter in light mode";
      homepage = "https://extensions.bulwarkmail.org/extension/palenight";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  poimandres = mkBulwarkTheme (finalAttrs: {
    pname = "bulwark-theme-poimandres";
    version = "1.0.2";
    src = fetchFromGitHub {
      owner = "bulwarkmail";
      repo = "themes";
      tag = "poimandres@${finalAttrs.version}";
      hash = "sha256-xhN94Qj0sMY20BjMS2ZXEamYYiQVUrsVe5VNqulawSE=";
    };
    sourceRoot = "${finalAttrs.src.name}/poimandres";
    meta = {
      description = "Minimal blueberry-slate dark mode with bright mint accents from Poimandres, paired with a cool mist light mode";
      homepage = "https://extensions.bulwarkmail.org/extension/poimandres";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  rose-pine = mkBulwarkTheme (finalAttrs: {
    pname = "bulwark-theme-rose-pine";
    version = "1.0.2";
    src = fetchFromGitHub {
      owner = "bulwarkmail";
      repo = "themes";
      tag = "rose-pine@${finalAttrs.version}";
      hash = "sha256-xhN94Qj0sMY20BjMS2ZXEamYYiQVUrsVe5VNqulawSE=";
    };
    sourceRoot = "${finalAttrs.src.name}/rose-pine";
    meta = {
      description = "Soft linen Dawn in light mode and deep plum Main in dark mode from the Rosé Pine palette, with rose and pine accents";
      homepage = "https://extensions.bulwarkmail.org/extension/rose-pine";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  roundcube-elastic = mkBulwarkTheme (finalAttrs: {
    pname = "bulwark-theme-roundcube-elastic";
    version = "1.1.1";
    src = fetchFromGitHub {
      owner = "bulwarkmail";
      repo = "themes";
      tag = "roundcube-elastic@${finalAttrs.version}";
      hash = "sha256-xhN94Qj0sMY20BjMS2ZXEamYYiQVUrsVe5VNqulawSE=";
    };
    sourceRoot = "${finalAttrs.src.name}/roundcube-elastic";
    meta = {
      description = "Looks and arranges the window like Roundcube’s Elastic skin: a dark task menu, one header bar with labelled buttons and a compact list";
      homepage = "https://extensions.bulwarkmail.org/extension/roundcube-elastic";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  slate = mkBulwarkTheme (finalAttrs: {
    pname = "bulwark-theme-slate";
    version = "1.1.1";
    src = fetchFromGitHub {
      owner = "bulwarkmail";
      repo = "themes";
      tag = "slate@${finalAttrs.version}";
      hash = "sha256-yK2iheO+cq7E5LxioCYmdRIWuMuw/ylCL8//6AMoysc=";
    };
    sourceRoot = "${finalAttrs.src.name}/slate";
    meta = {
      description = "Cool greys with rounded panes on a darker frame";
      homepage = "https://extensions.bulwarkmail.org/extension/slate";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  solarized = mkBulwarkTheme (finalAttrs: {
    pname = "bulwark-theme-solarized";
    version = "1.0.1";
    src = fetchFromGitHub {
      owner = "bulwarkmail";
      repo = "themes";
      tag = "solarized@${finalAttrs.version}";
      hash = "sha256-xhN94Qj0sMY20BjMS2ZXEamYYiQVUrsVe5VNqulawSE=";
    };
    sourceRoot = "${finalAttrs.src.name}/solarized";
    meta = {
      description = "Ethan Schoonover’s Solarized palette: warm paper in light mode, deep teal in dark mode";
      homepage = "https://extensions.bulwarkmail.org/extension/solarized";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  tokyo-night = mkBulwarkTheme (finalAttrs: {
    pname = "bulwark-theme-tokyo-night";
    version = "1.0.2";
    src = fetchFromGitHub {
      owner = "bulwarkmail";
      repo = "themes";
      tag = "tokyo-night@${finalAttrs.version}";
      hash = "sha256-xhN94Qj0sMY20BjMS2ZXEamYYiQVUrsVe5VNqulawSE=";
    };
    sourceRoot = "${finalAttrs.src.name}/tokyo-night";
    meta = {
      description = "Deep indigo night with crisp sapphire blue accents and a cool daylight variant, built from the Tokyo Night palette";
      homepage = "https://extensions.bulwarkmail.org/extension/tokyo-night";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
  vesper = mkBulwarkTheme (finalAttrs: {
    pname = "bulwark-theme-vesper";
    version = "1.0.2";
    src = fetchFromGitHub {
      owner = "bulwarkmail";
      repo = "themes";
      tag = "vesper@${finalAttrs.version}";
      hash = "sha256-xhN94Qj0sMY20BjMS2ZXEamYYiQVUrsVe5VNqulawSE=";
    };
    sourceRoot = "${finalAttrs.src.name}/vesper";
    meta = {
      description = "Ultra-minimal deep obsidian with warm peach and peppermint accents from Vesper, paired with a quiet alabaster light mode";
      homepage = "https://extensions.bulwarkmail.org/extension/vesper";
      license = lib.licenses.agpl3Only;
      maintainers = with lib.maintainers; [ Cameo007 ];
    };
  });
}
