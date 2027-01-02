{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "protoc-gen-validate";
  version = "1.3.4";

  src = fetchFromGitHub {
    owner = "bufbuild";
    repo = "protoc-gen-validate";
    rev = "v${finalAttrs.version}";
    sha256 = "sha256-vexX7MdKkCrM1xRNHh2kKnW3F1zb5oaDMxt819amEPY=";
  };

  vendorHash = "sha256-r4oT4Jd21hQccvGEqOXpEKqUy6lvMKN+vF8e2KxY6oQ=";

  excludedPackages = [ "tests" ];

  __structuredAttrs = true;

  meta = {
    description = "Protobuf plugin for generating polyglot message validators";
    homepage = "https://github.com/envoyproxy/protoc-gen-validate";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ matthewpi ];
  };
})
