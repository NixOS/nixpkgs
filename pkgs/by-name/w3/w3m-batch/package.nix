{
  w3m,
  imlib2-nox,
}:

w3m.override {
  # Version for batch text processing, not a good browser
  graphicsSupport = false;
  mouseSupport = false;
  x11Support = false;
  imlib2 = imlib2-nox;
}
