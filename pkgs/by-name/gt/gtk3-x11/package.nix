{
  gtk3,
  cairo,
  pango,
}:

# On darwin gtk uses cocoa by default instead of x11.
gtk3.override {
  cairo = cairo.override { x11Support = true; };
  pango = pango.override {
    cairo = cairo.override { x11Support = true; };
    x11Support = true;
  };
  x11Support = true;
}
