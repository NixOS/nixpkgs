{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "thrift-ls";
  version = "0.2.13";

  src = fetchFromGitHub {
    owner = "joyme123";
    repo = "thrift-ls";
    rev = "v${finalAttrs.version}";
    hash = "sha256-qNmbbQIjpFI/ilO7caisu9W9fx305lzcWn32WVnT9vA=";
  };

  vendorHash = "sha256-0P9u5pnsRUngH5edC9WwRpI7L/LcqJbX6F/048LNWZw=";

  postInstall = ''
    mv $out/bin/thrift-ls $out/bin/thriftls
  '';

  ldflags = [
    "-s"
    "-w"
  ];

  meta = {
    description = "Thrift Language Server";
    homepage = "https://github.com/joyme123/thrift-ls";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      callumio
      hughmandalidis
    ];
    mainProgram = "thriftls";
  };
})
