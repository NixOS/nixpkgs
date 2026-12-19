{
  lib,
  yoda,
}:

lib.lowPrio (
  yoda.override {
    withRootSupport = true;
  }
)
