{
  lib,
  buildGoModule,
  fetchFromGitHub,
  installShellFiles,
}:

buildGoModule (finalAttrs: {
  pname = "onmetal-image";
  version = "0.1.1";

  src = fetchFromGitHub {
    owner = "onmetal";
    repo = "onmetal-image";
    rev = "v${finalAttrs.version}";
    hash = "sha256-KvOBvAIE9V2bj5prdcc8G5ifHsvybHBCYWrI4fWtdvE=";
  };

  vendorHash = "sha256-aCL8hLcBnIs5BJM7opIwcOLvOS3uL9mYXs1vOAMlX/M=";

  nativeBuildInputs = [
    installShellFiles
  ];

  postInstall = ''
    mv $out/bin/cmd $out/bin/onmetal-image

    installShellCompletion --cmd onmetal-image \
      --bash <($out/bin/onmetal-image completion bash) \
      --fish <($out/bin/onmetal-image completion fish) \
      --zsh <($out/bin/onmetal-image completion zsh)
  '';

  __structuredAttrs = true;

  meta = {
    description = "Onmetal OCI Image Specification, Library and Tooling";
    homepage = "https://github.com/onmetal/onmetal-image";
    license = lib.licenses.asl20;
    maintainers = [ ];
    mainProgram = "onmetal-image";
  };
})
