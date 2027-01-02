{
  lib,
  stdenv,
  buildGoModule,
  fetchFromGitHub,
  iana-etc,
  installShellFiles,
  libredirect,
}:

buildGoModule (finalAttrs: {
  pname = "hof";
  version = "0.6.10";

  src = fetchFromGitHub {
    owner = "hofstadter-io";
    repo = "hof";
    rev = "v${finalAttrs.version}";
    hash = "sha256-okc11mXqB/PaXd0vsRuIIL70qWSFprvsZJtE6PvCaIg=";
  };

  patches = [
    # https://github.com/hofstadter-io/hof/pull/411
    ./go-testdeps-modulepath.patch
  ];

  nativeBuildInputs = [
    installShellFiles
  ]
  ++ lib.optional stdenv.hostPlatform.isDarwin libredirect.hook;

  vendorHash = "sha256-mLOWnHzKw/B+jFNuswejEnYbPxFkk95I/BWeHRTH55I=";

  subPackages = [ "./cmd/hof" ];

  postInstall =
    lib.optionalString stdenv.hostPlatform.isDarwin ''
      export NIX_REDIRECTS=/etc/protocols=${iana-etc}/etc/protocols:/etc/services=${iana-etc}/etc/services
    ''
    + ''
      local INSTALL="$out/bin/hof"
      installShellCompletion --cmd hof \
        --bash <($out/bin/hof completion bash) \
        --fish <($out/bin/hof completion fish) \
        --zsh <($out/bin/hof completion zsh)
    '';

  meta = {
    homepage = "https://github.com/hofstadter-io/hof";
    description = "Framework that joins data models, schemas, code generation, and a task engine. Language and technology agnostic";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ jfvillablanca ];
    mainProgram = "hof";
  };
})
