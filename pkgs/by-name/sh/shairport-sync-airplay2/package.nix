# nixpkgs-update: no auto update
{ shairport-sync }:
shairport-sync.override {
  enableAirplay2 = true;
}
