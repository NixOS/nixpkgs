{
  pkgs ? import <nixpkgs> { },
  step-cli ? pkgs.step-cli,
  runCommand ? pkgs.runCommand,
}:
runCommand "step-snakeoil-ca"
  {
    nativeBuildInputs = [ step-cli ];
  }
  ''
    mkdir $out
    step crypto rand > $out/root-password.txt
    step crypto rand > $out/intermediate-password.txt

    step certificate create "Snakeoil Root CA" \
      --password-file=$out/root-password.txt \
      --profile root-ca \
      --not-after 2050-01-01T00:00:00Z \
      $out/root_ca.crt $out/root_ca.key

    step certificate create "Snakeoil Intermediate CA 1" \
      --password-file=$out/intermediate-password.txt \
      --ca-password-file=$out/root-password.txt \
      --profile intermediate-ca \
      --ca $out/root_ca.crt \
      --ca-key $out/root_ca.key \
      --not-after 2050-01-01T00:00:00Z \
      $out/intermediate_ca.crt $out/intermediate_ca.key
  ''
