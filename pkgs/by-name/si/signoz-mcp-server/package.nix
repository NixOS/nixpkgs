{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:
buildGoModule rec {
  pname = "signoz-mcp-server";
  version = "1.3.0";

  src = fetchFromGitHub {
    owner = "SigNoz";
    repo = "signoz-mcp-server";
    rev = "v${version}";
    hash = "sha256-das0e27nm94M+ZctANgdvOHTo/bsbpnglZbdMc9tfAk=";
  };

  vendorHash = "sha256-OxfaStD5Wy9Q1BUvsJ7tiZrqt9kPaCV6YRpTZyRWPj4=";

  subPackages = [ "cmd/server" ];

  postInstall = ''
    mv "$out/bin/server" "$out/bin/signoz-mcp-server"
  '';

  ldflags = [
    "-s"
    "-w"
    "-X 'github.com/SigNoz/signoz-mcp-server/pkg/version.Version=v${version}'"
  ];

  # keep release version ldflags out of test binaries (tests expect the default "dev" version)
  checkFlags = [
    "-ldflags="
  ];

  __structuredAttrs = true;

  meta = {
    description = "MCP server for SigNoz";
    homepage = "https://github.com/SigNoz/signoz-mcp-server";
    license = lib.licenses.asl20;
    mainProgram = "signoz-mcp-server";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
}
