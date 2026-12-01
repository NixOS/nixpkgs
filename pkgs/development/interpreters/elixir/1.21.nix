import ./generic-builder.nix {
  version = "1.21.0-rc.0";
  hash = "sha256-zkl6i2fiIPbLR1GP0FhYPK5jOaCJ+Mi3aFRRujWr7bk=";
  # https://elixir.hexdocs.pm/1.21.0-rc.0/compatibility-and-deprecations.html#between-elixir-and-erlang-otp
  minimumOTPVersion = "27";
  maximumOTPVersion = "29";
}
