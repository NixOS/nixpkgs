{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  python312,
  makeWrapper,
  buildFHSEnv,
}:

let
  pname = "strata-cli";
  version = "0.2.30";
  rev = "68d642db54d4e41054f74ff09d9d173dbcaa446d";

  python = python312.withPackages (
    ps: with ps; [
      jinja2
      numpy
      pillow
      psutil
      pyyaml
      regex
      requests
      textual
      tqdm
      truststore
      zstandard
    ]
  );

  meta = {
    description = "Terminal interface for running local language models with Strata";
    homepage = "https://github.com/Niko1221/Strata";
    changelog = "https://github.com/Niko1221/Strata/releases/tag/v${version}";
    license = lib.licenses.mit;
    mainProgram = "strata";
    sourceProvenance = with lib.sourceTypes; [ fromSource ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];
  };

  terminal = stdenvNoCC.mkDerivation {
    inherit pname version meta;

    src = fetchFromGitHub {
      owner = "Niko1221";
      repo = "Strata";
      inherit rev;
      hash = "sha256-A1bZGvsA/KZEGDAv38KHL6/ipQZYT5x9sr32NDDWFlU=";
    };

    nativeBuildInputs = [
      makeWrapper
      python312
    ];

    # Keep signed engine updates while letting Nix manage the installed Control.
    patches = [ ./nix-managed-control.patch ];

    postPatch = ''
      substituteInPlace terminal/strata_cli/update_cmd.py \
        --replace-fail 'for this PC (and Control)' 'for this PC' \
        --replace-fail ' (engine and Control)' ""
    '';

    dontBuild = true;

    installPhase = ''
      runHook preInstall

      mkdir -p "$out/share/strata"
      python3 -B - "$out/share/strata" "${rev}" <<'PY'
      import shutil
      import sys
      from pathlib import Path

      sys.path.insert(0, "tools/packaging")
      import package_terminal as upstream

      root = Path(sys.argv[1])
      for item in upstream.PAYLOAD:
          source = upstream.source_of(item)
          dest = root / item
          dest.parent.mkdir(parents=True, exist_ok=True)
          if source.is_dir():
              shutil.copytree(source, dest, ignore=upstream.ignore)
          else:
              shutil.copy2(source, dest)

      upstream.add_installer(root)
      for item in upstream.TOOLS_SUBSET:
          shutil.copy2(upstream.ROOT / "tools" / item, root / "tools" / item)

      (root / "VERSION").write_text(upstream._source_version() + "\n", encoding="utf-8")
      (root / "COMMIT").write_text(sys.argv[2] + "\n", encoding="utf-8")
      PY

      install -Dm644 LICENSE "$out/share/licenses/strata-cli/LICENSE"

      makeWrapper "${lib.getExe python}" "$out/bin/strata" \
        --add-flags "$out/share/strata/strata.py" \
        --unset PYTHONHOME \
        --unset PYTHONPATH \
        --set PYTHONNOUSERSITE 1 \
        --set STRATA_NO_HANDOVER 1

      runHook postInstall
    '';

    doInstallCheck = true;
    installCheckPhase = ''
      runHook preInstallCheck

      "$out/bin/strata" --version | grep -F "${version}"
      ${lib.getExe python} -c "import jinja2, numpy, PIL, psutil, regex, requests, textual, tqdm, truststore, yaml, zstandard"

      runHook postInstallCheck
    '';
  };
in
# Downloaded engine executables have a standard ELF interpreter and their file
# digests are verified by Strata. Let them run unmodified in an FHS environment.
if stdenvNoCC.hostPlatform.isLinux then
  buildFHSEnv {
    inherit pname version meta;
    executableName = "strata";
    runScript = lib.getExe terminal;
    dieWithParent = false;
    targetPkgs =
      pkgs: with pkgs; [
        libgcc
        openssl
        pciutils
        vulkan-loader
        zlib
      ];
  }
else
  terminal
