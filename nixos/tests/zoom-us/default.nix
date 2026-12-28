{ runTest, ... }:
{
  sway = runTest ./sway.nix;
  x11 = runTest ./x11.nix;
}
