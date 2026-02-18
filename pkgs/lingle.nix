{
  lib,
  stdenvNoCC,
  fetchurl,
  makeWrapper,
  temurin-bin-25,
  java ? temurin-bin-25,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "lingle";
  version = "1.1";

  src = fetchurl {
    url = "https://github.com/flammablebunny/Lingle/releases/download/v.1.1.0/Lingle-v1.1.jar";
    hash = "sha256-oOD8ouBwKaF2Bk7KgPKndIZ+ZYXx1RuUtSV0eN8k6Gk=";
  };

  nativeBuildInputs = [ makeWrapper ];

  dontUnpack = true;

  installPhase = ''
    runHook preInstall

    install -Dm644 $src $out/share/lingle/lingle.jar

    makeWrapper ${lib.getExe java} $out/bin/lingle \
        --add-flags "-jar $out/share/lingle/lingle.jar"

    runHook postInstall
  '';

  meta = {
    description = "All-purpose linux tool for mcsr, designed to setup and be used alongside tesselslate's waywall / resseti ";
    homepage = "https://github.com/flammablebunny/Lingle";
    platforms = lib.platforms.linux;
    mainProgram = "lingle";
  };
})
