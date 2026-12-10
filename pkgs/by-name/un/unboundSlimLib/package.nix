{ unbound, ... }@args:
unbound.override {
  slimLibOnly = true;
}
// removeAttrs args [ "unbound" ]
