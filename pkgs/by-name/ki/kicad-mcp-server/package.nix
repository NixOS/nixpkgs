{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchNpmDeps,
  nodejs,
  npmHooks,
  makeWrapper,
  python3,
  kicad,
  at-spi2-core,
  gobject-introspection,
  wrapGAppsNoGuiHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "kicad-mcp-server";
  version = "2.10.0";

  src = fetchFromGitHub {
    owner = "mixelpixx";
    repo = "KiCAD-MCP-Server";
    tag = "v${finalAttrs.version}";
    hash = "sha256-d8g/8MCHeLFMtqzls7ir3zyRxrah0/bxHoXDOv1NjnI=";
  };

  npmDeps = fetchNpmDeps {
    inherit (finalAttrs) src;
    hash = "sha256-8b8gPCN+t7Jt1Or4hGm7uTpoj1yTeDFfNrfL4aSCa/0=";
  };

  nativeBuildInputs = [
    nodejs
    npmHooks.npmConfigHook
    makeWrapper
    # Collects the typelib directories of buildInputs into GI_TYPELIB_PATH,
    # which is what wrapGAppsNoGuiHook turns into gappsWrapperArgs.
    gobject-introspection
    wrapGAppsNoGuiHook
  ];

  buildInputs = [
    # Only for the typelibs its AT-SPI backend reads KiCad's widget tree with.
    at-spi2-core
  ];

  dontWrapGApps = true;

  # Creating a project copies a schematic template out of the installation,
  # and shutil.copy carries over its mode - read-only in the store - so the
  # write that follows it fails. copyfile leaves the mode to the umask.
  postPatch = ''
    substituteInPlace python/commands/project.py \
      --replace-fail \
        'shutil.copy(template_sch_path, schematic_path)' \
        'shutil.copyfile(template_sch_path, schematic_path)'
  '';

  buildPhase = ''
    runHook preBuild

    npm run build
    npm prune --omit=dev

    runHook postBuild
  '';

  # The server resolves its Python backend and its configuration relative to
  # the directory holding dist/, and spawns the backend with $KICAD_PYTHON.
  # That backend drives pcbnew itself rather than going through KiCad's own
  # wrapper, so it needs the same library path variables: the stock library
  # tables are written in terms of them, and its fallbacks are FHS paths.
  installPhase = ''
    runHook preInstall

    mkdir -p $out/lib/kicad-mcp-server
    cp -r dist python config node_modules package.json $out/lib/kicad-mcp-server/

    runHook postInstall
  '';

  # Wrapped here, not in installPhase, because wrapGAppsNoGuiHook only fills
  # gappsWrapperArgs - the typelib path the AT-SPI backend needs - in preFixup.
  postFixup = ''
    makeWrapper ${lib.getExe nodejs} $out/bin/kicad-mcp-server \
      "''${gappsWrapperArgs[@]}" \
      --add-flags $out/lib/kicad-mcp-server/dist/index.js \
      --set-default KICAD_PYTHON ${lib.getExe finalAttrs.passthru.pyInterpreter} \
      --set-default KICAD10_FOOTPRINT_DIR ${kicad.libraries.footprints}/share/kicad/footprints \
      --set-default KICAD10_SYMBOL_DIR ${kicad.libraries.symbols}/share/kicad/symbols \
      --set-default KICAD10_3DMODEL_DIR ${kicad.libraries.packages3d}/share/kicad/3dmodels \
      --set-default KICAD10_TEMPLATE_DIR ${kicad.template_dir} \
      --prefix PATH : ${lib.makeBinPath [ kicad ]}
  '';

  passthru = {
    pyPkgs =
      ps: with ps; [
        cairosvg
        colorlog
        # pcbnew, KiCad's own module, from `python3Packages.kicad`. The `ps.`
        # is needed because `with` does not shadow this file's kicad
        # argument - the top level application - which a bare kicad would
        # resolve to instead.
        ps.kicad
        kicad-python
        kicad-skip
        pillow
        pydantic
        # The AT-SPI GUI driver reads KiCad's widget tree through gi
        pygobject3
        pymupdf
        python-dotenv
        requests
        sexpdata
      ];
    pyInterpreter = python3.withPackages finalAttrs.passthru.pyPkgs;
  };

  strictDeps = true;
  __structuredAttrs = true;

  meta = {
    description = "MCP server driving KiCad's board and schematic editors for LLM-assisted PCB design";
    homepage = "https://github.com/mixelpixx/KiCAD-MCP-Server";
    changelog = "https://github.com/mixelpixx/KiCAD-MCP-Server/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.mit;
    mainProgram = "kicad-mcp-server";
    maintainers = with lib.maintainers; [ doronbehar ];
  };
})
