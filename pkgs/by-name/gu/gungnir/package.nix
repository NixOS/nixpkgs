{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "gungnir";
  version = "1.5.0";

  src = fetchFromGitHub {
    owner = "g0ldencybersec";
    repo = "gungnir";
    rev = "v${finalAttrs.version}";
    hash = "sha256-Mfi+9Ms6zCbeYd8lJTtp1WXEH225QD4TrbHk4s2Li/I=";
  };

  vendorHash = "sha256-mrNYLR/KUyyLTfU7Q8+hbTRgvVLiooBHlwax2Z5Kz+A=";

  ldflags = [
    "-s"
    "-w"
  ];

  meta = {
    description = "Command-line tool that continuously monitors certificate transparency (CT) logs for newly issued SSL/TLS certificates";
    homepage = "https://github.com/g0ldencybersec/gungnir";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ cherrykitten ];
    mainProgram = "gungnir";
  };
})
