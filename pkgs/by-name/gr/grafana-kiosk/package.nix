{
  lib,
  buildGoModule,
  fetchFromGitHub,
  chromium,
  makeWrapper,
}:

buildGoModule (finalAttrs: {
  pname = "grafana-kiosk";
  version = "1.0.14";

  src = fetchFromGitHub {
    owner = "grafana";
    repo = "grafana-kiosk";
    rev = "v${finalAttrs.version}";
    hash = "sha256-js8LNA1hHOgY+oLOT/AV/I6gSQLfFKbglMzOhnqiDlk=";
  };

  vendorHash = "sha256-8tIKigg2dxdu7oVSadEb/uUK2MPgLGQwqmqVrq0O338=";

  nativeBuildInputs = [ makeWrapper ];
  postFixup = ''
    wrapProgram $out/bin/grafana-kiosk --prefix PATH : ${lib.makeBinPath [ chromium ]}
  '';

  meta = {
    description = "Kiosk Utility for Grafana";
    homepage = "https://github.com/grafana/grafana-kiosk";
    changelog = "https://github.com/grafana/grafana-kiosk/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ marcusramberg ];
    mainProgram = "grafana-kiosk";
  };
})
