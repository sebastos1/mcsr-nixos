{
  lib,
  stdenv,
  cmake,
  fetchFromGitHub,
  sdl3,
  sdl3-ttf,
  sdl3-image,
  curl,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "advancely";
  version = "1.1.1";

  src = fetchFromGitHub {
    owner = "LNXSeus";
    repo = "Advancely";
    tag = "v${finalAttrs.version}";
    hash = "sha256-YD7ObBap5XzjBctpZ1zip3t60UWp8XkRZo8oepp2PoM=";
  };

  nativeBuildInputs = [ cmake ];

  buildInputs = [
    sdl3
    sdl3-image
    sdl3-ttf
    curl
  ];

  postPatch = ''
    substituteInPlace packaging/linux/launcher \
      --replace-fail "/usr/share" "$out/share"
  '';

  meta = {
    description = "Highly customizable and interactive tool to track Minecraft progress beyond just Advancements.";
    homepage = "https://github.com/LNXSeus/Advancely";
    platforms = lib.platforms.linux;
    mainProgram = "advancely";
  };
})
