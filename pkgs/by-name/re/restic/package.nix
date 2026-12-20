import ./generic.nix rec {
  version = "0.20.0";
  src = {
    owner = "restic";
    repo = "restic";
    tag = "v${version}";
    hash = "sha256-gw6lxLeuD33KGpUurYERK4AgntBHe38lmG6coQlFIR0=";
  };
  vendorHash = "sha256-0X3DE/thqkDe0dKLboz9YrN5xTMwroovEbmjq2PNyek=";
}
