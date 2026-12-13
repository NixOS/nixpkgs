{
  lib,
  buildGoModule,
  fetchFromGitHub,
  iana-etc,
  libredirect,
  stdenv,
}:

buildGoModule (
  finalAttrs:
  {
    pname = "matcha-rss-digest";
    version = "0.9.0";

    src = fetchFromGitHub {
      owner = "piqoni";
      repo = "matcha";
      rev = "v${finalAttrs.version}";
      hash = "sha256-ezwZmJVJjbrrWJAsZ3+CUZ7K4WpA1HLKL9V+kTZTfj8=";
    };

    vendorHash = "sha256-CURFy92K4aNF9xC8ik6RDadRAvlw8p3Xc+gWE2un6cc=";

    meta = {
      homepage = "https://github.com/piqoni/matcha";
      description = "Daily digest generator from a list of RSS feeds";
      license = lib.licenses.mit;
      mainProgram = "matcha";
      maintainers = [ ];
    };
  }
  // lib.optionalAttrs stdenv.hostPlatform.isDarwin {
    nativeCheckInputs = [ libredirect.hook ];

    preCheck = ''
      # modernc.org/libc reads /etc/protocols and /etc/services during init
      export NIX_REDIRECTS=/etc/protocols=${iana-etc}/etc/protocols:/etc/services=${iana-etc}/etc/services
    '';
  }
)
