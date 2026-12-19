{
  lib,
  stdenv,
  buildVscode,
  fetchurl,
  appimageTools,
  undmg,
  ripgrep,
  commandLineArgs ? "",
  useVSCodeRipgrep ? stdenv.hostPlatform.isDarwin,
}:

let
  inherit (stdenv) hostPlatform;

  sourcesJson = lib.importJSON ./sources.json;
  sources = lib.mapAttrs (
    _: info:
    fetchurl {
      inherit (info) url hash;
    }
  ) sourcesJson.sources;

  source = sources.${hostPlatform.system};
in
(buildVscode rec {
  inherit commandLineArgs useVSCodeRipgrep;
  inherit (sourcesJson) version;
  # Cursor reports vscode >= 1.122 but, until 3.29, still shipped @vscode/ripgrep.
  # Since 3.30 the rg binary lives in @cursor/ripgrep-<platform> (see prePatch below).
  # Capping the build-time vscodeVersion avoids modifying the notarized app bundle on Darwin.
  vscodeVersion =
    if lib.versionAtLeast sourcesJson.vscodeVersion "1.122.0" then
      "1.121.0"
    else
      sourcesJson.vscodeVersion;

  pname = "cursor";

  executableName = "cursor";
  longName = "Cursor";
  shortName = "cursor";
  libraryName = "cursor";
  iconName = "cursor";

  src =
    if hostPlatform.isLinux then
      appimageTools.extract {
        inherit pname version;
        src = source;
      }
    else
      source;

  # for unpacking the DMG
  extraNativeBuildInputs = lib.optionals hostPlatform.isDarwin [ undmg ];

  sourceRoot =
    if hostPlatform.isLinux then
      "${pname}-${version}-extracted/usr/share/cursor"
    else
      "Grok Build.app"; # renamed from "Cursor.app" in recent releases

  tests = { };

  updateScript = ./update.sh;

  # Editing the `cursor` binary within the app bundle causes the bundle's signature
  # to be invalidated, which prevents launching starting with macOS Ventura, because Cursor is notarized.
  # See https://eclecticlight.co/2022/06/17/app-security-changes-coming-in-ventura/ for more information.
  dontFixup = stdenv.hostPlatform.isDarwin;

  # Cursor ships a launcher script that resolves its own VSCODE_PATH.
  patchVSCodePath = false;

  meta = {
    description = "AI-powered code editor built on vscode";
    homepage = "https://cursor.com";
    changelog = "https://cursor.com/changelog";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    maintainers = with lib.maintainers; [
      aspauldingcode
      prince213
      qweered
    ];
    platforms = [
      "aarch64-linux"
      "x86_64-linux"
    ]
    ++ lib.platforms.darwin;
    mainProgram = "cursor";
    mainDarwinApp = "Cursor.app";
  };
}).overrideAttrs
  (
    oldAttrs:
    let
      # Cursor >= 3.30 moved its bundled ripgrep from
      # @vscode/ripgrep/bin/rg to @cursor/ripgrep-<platform>/bin/rg, and
      # @vscode/ripgrep now resolves rgPath to the new location at runtime.
      nodeModulesPath =
        if hostPlatform.isDarwin then
          "Contents/Resources/app/node_modules"
        else
          "resources/app/node_modules";
      cursorRipgrepPlatform =
        {
          x86_64-linux = "linux-x64";
          aarch64-linux = "linux-arm64";
          x86_64-darwin = "darwin-x64";
          aarch64-darwin = "darwin-arm64";
        }
        .${hostPlatform.system} or (throw "code-cursor: unknown platform ${hostPlatform.system}");
      oldRipgrep = "${nodeModulesPath}/@vscode/ripgrep/bin/rg";
      cursorRipgrep = "${nodeModulesPath}/@cursor/ripgrep-${cursorRipgrepPlatform}/bin/rg";
    in
    {
      # buildVscode's postPatch expects rg at the old @vscode/ripgrep path.
      # Put a placeholder there so that step succeeds, then apply the same
      # treatment to the real binary at the new @cursor path.
      prePatch = (oldAttrs.prePatch or "") + ''
        mkdir -p "$(dirname "${oldRipgrep}")"
        touch "${oldRipgrep}"
      '';

      postPatch =
        (oldAttrs.postPatch or "")
        + (
          if hostPlatform.isLinux then
            ''
              rm "${oldRipgrep}"
              rm "${cursorRipgrep}"
              ln -s ${lib.getExe ripgrep} "${cursorRipgrep}"
            ''
          else
            ''
              chmod +x "${cursorRipgrep}"
            ''
        );

      autoPatchelfIgnoreMissingDeps =
        (oldAttrs.autoPatchelfIgnoreMissingDeps or [ ])
        ++ lib.optionals (stdenv.hostPlatform.isLinux && !stdenv.hostPlatform.isMusl) [
          "libc.musl-*.so.*" # musl-based node modules are not used on glibc systems
        ];

      preFixup =
        (oldAttrs.preFixup or "")
        + lib.optionalString hostPlatform.isLinux ''
          sed -i '/^Keywords=/a MimeType=application/x-cursor-workspace;' \
            $out/share/applications/cursor.desktop
        '';
      postInstall =
        (oldAttrs.postInstall or "")
        + lib.optionalString hostPlatform.isLinux ''
          install -Dm644 ../mime/packages/cursor-workspace.xml -t $out/share/mime/packages
          rm -f $out/lib/cursor/resources/appimageupdatetool.AppImage
        '';
    }
  )
