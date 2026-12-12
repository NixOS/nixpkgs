{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "trillian";
  version = "1.8.1";
  vendorHash = "sha256-l9C+Lfjet3+KtAqWMk0Phzmxme0Au0fXnWYifKy1cdQ=";

  src = fetchFromGitHub {
    owner = "google";
    repo = "trillian";
    rev = "v${finalAttrs.version}";
    sha256 = "sha256-7Ix6vJmz7oKO25flL5BR/KiyuAwY3mOLEvwoIuNVH/0=";
  };

  subPackages = [
    "cmd/trillian_log_server"
    "cmd/trillian_log_signer"
    "cmd/createtree"
    "cmd/deletetree"
    "cmd/updatetree"
  ];

  __darwinAllowLocalNetworking = true;

  meta = {
    homepage = "https://github.com/google/trillian";
    description = "Transparent, highly scalable and cryptographically verifiable data store";
    license = lib.licenses.asl20;
    maintainers = [ ];
  };
})
