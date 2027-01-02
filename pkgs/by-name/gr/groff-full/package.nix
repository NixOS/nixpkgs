{
  groff,
}@args:

groff.override (
  {
    enableGhostscript = true;
    enableHtml = true;
    enableIconv = true;
    enableLibuchardet = true;
    enableUrwFonts = true;
    enableGraphTools = true;
  }
  // removeAttrs args [ "groff" ]
)
