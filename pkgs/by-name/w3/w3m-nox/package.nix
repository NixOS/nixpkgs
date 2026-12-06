{
  w3m,
  imlib2-nox,
}:

w3m.override {
  # Version without X11
  x11Support = false;
  imlib2 = imlib2-nox;
}
