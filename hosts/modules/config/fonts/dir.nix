{
  fonts.fontDir = {
    enable = true;
    decompressFonts = true;
  };

  # fontDir otherwise bakes its font path into Xwayland, which misses the binary
  # cache and compiles locally. Only legacy X core fonts use that path.
  programs.xwayland.defaultFontPath = "";
}
