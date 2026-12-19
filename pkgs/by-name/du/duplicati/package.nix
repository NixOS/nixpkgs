{
  lib,
  stdenv,
  buildDotnetModule,
  fetchFromGitHub,
  fetchurl,
  autoPatchelfHook,
  dotnetCorePackages,
  icu,
  openssl,
  krb5,
}:

let
  version = "2.4.1.2";
  channel = "stable";
  buildDate = "2026-11-30";
  ngclientVersion = "0.0.251";
  ngclientHash = "sha512-xfyI0mGJOp2sPqsACky8XVoEMGn1QCYyyLm9ueJXYkyUVVd4GqkR4oCp5qd7NuAKw19FO1YzIyIl27vXP5ImDQ==";

  ngclient = stdenv.mkDerivation {
    pname = "ngclient";
    version = ngclientVersion;
    src = fetchurl {
      url = "https://registry.npmjs.org/@duplicati/ngclient/-/ngclient-${ngclientVersion}.tgz";
      hash = ngclientHash;
    };

    strictDeps = true;
    __structuredAttrs = true;

    dontUnpack = true;
    dontBuild = true;
    dontFixup = true;

    installPhase = ''
      mkdir -p $out/browser
      tar --strip-components=1 -xzf "$src" -C "$out/browser"
      substituteInPlace $out/browser/index.html \
          --replace-fail '<base href="/">' '<base href="/ngclient/">'
    '';
  };
in
buildDotnetModule {
  pname = "duplicati";
  inherit version channel buildDate;
  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "duplicati";
    repo = "duplicati";
    tag = "v${version}_${channel}_${buildDate}";
    hash = "sha256-a8Vm7+wX24PamIFBCavmIx6V2v0dC9FuWo7RGiJbL3k=";
    stripRoot = true;
  };

  nugetDeps = ./deps.json;

  dotnet-sdk = dotnetCorePackages.sdk_10_0;
  dotnet-runtime = dotnetCorePackages.aspnetcore_10_0;

  enableParallelBuilding = false;

  nativeBuildInputs = lib.optionals stdenv.hostPlatform.isLinux [ autoPatchelfHook ];

  buildInputs = [
    icu
    openssl
    krb5
  ];

  autoPatchelfIgnoreMissingDeps =
    lib.optionals (!stdenv.hostPlatform.isMusl) [
      "libc.musl-x86_64.so.1"
      "libc.musl-aarch64.so.1"
      "libc.musl-armv7.so.1"
    ]
    ++ [
      "liblog.so"
    ];

  executables = [
    "Duplicati.Agent"
    "Duplicati.CommandLine"
    "Duplicati.CommandLine.AutoUpdater"
    "Duplicati.CommandLine.BackendTester"
    "Duplicati.CommandLine.BackendTool"
    "Duplicati.CommandLine.DatabaseTool"
    "Duplicati.CommandLine.RecoveryTool"
    "Duplicati.CommandLine.SecretTool"
    "Duplicati.CommandLine.ServerUtil"
    "Duplicati.CommandLine.SharpAESCrypt"
    "Duplicati.CommandLine.Snapshots"
    "Duplicati.CommandLine.SourceTool"
    "Duplicati.CommandLine.SyncTool"
    "Duplicati.GUI.TrayIcon"
    "Duplicati.Server"
    "Duplicati.Service"
  ];

  postPatch = ''
    sed -i '/\(Duplicati.ShellExtension\|Duplicati.Library.WindowsModules\|Duplicati.WindowsModulesLoader\|Duplicati.UnitTest\).csproj/d' Duplicati.slnx

    rm -rf Duplicati/Server/webroot/ngclient
    ln -s ${ngclient}/browser Duplicati/Server/webroot/ngclient
  '';

  postFixup = ''
    for mapping in \
      "Duplicati.Agent:duplicati-agent" \
      "Duplicati.GUI.TrayIcon:duplicati" \
      "Duplicati.Server:duplicati-server" \
      "Duplicati.Service:duplicati-service" \
      "Duplicati.CommandLine:duplicati-cli" \
      "Duplicati.CommandLine.SyncTool:duplicati-sync-tool" \
      "Duplicati.CommandLine.SourceTool:duplicati-source-tool" \
      "Duplicati.CommandLine.DatabaseTool:duplicati-database-tool" \
      "Duplicati.CommandLine.SharpAESCrypt:duplicati-aescrypt" \
      "Duplicati.CommandLine.AutoUpdater:duplicati-autoupdater" \
      "Duplicati.CommandLine.BackendTester:duplicati-backend-tester" \
      "Duplicati.CommandLine.BackendTool:duplicati-backend-tool" \
      "Duplicati.CommandLine.RecoveryTool:duplicati-recovery-tool" \
      "Duplicati.CommandLine.SecretTool:duplicati-secret-tool" \
      "Duplicati.CommandLine.ServerUtil:duplicati-server-util" \
      "Duplicati.CommandLine.Snapshots:duplicati-snapshots"
    do
      IFS=: read -r source target <<< "$mapping"
      mv "$out/bin/$source" "$out/bin/$target"
    done

    cp "$out/bin/duplicati-server" "$out/lib/duplicati/duplicati-server"
  '';

  passthru.updateScript = ./update.sh;

  meta = {
    description = "Free backup client that securely stores encrypted, incremental, compressed backups on cloud storage services and remote file servers";
    homepage = "https://www.duplicati.com/";
    license =
      with lib.licenses;
      AND [
        mit
        unfree
      ];
    maintainers = with lib.maintainers; [
      nyanloutre
      bot-wxt1221
      puiyq
    ];
    # platforms inherited from dotnet-sdk.
  };
}
