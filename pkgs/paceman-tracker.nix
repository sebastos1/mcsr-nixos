{
  lib,
  stdenvNoCC,
  fetchurl,
  makeWrapper,
  temurin-bin-25,
  java ? temurin-bin-25,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "paceman-tracker";
  version = "0.7.2";

  src = fetchurl {
    url = "https://github.com/PaceMan-MCSR/PaceMan-Tracker/releases/download/v${finalAttrs.version}/paceman-tracker-${finalAttrs.version}.jar";
    hash = "sha256-7ubfiArI9ka+/VgJ39GJwWBkPVaqGsrCoCXp3iL7gxI=";
  };

  nativeBuildInputs = [ makeWrapper ];

  dontUnpack = true;

  installPhase = ''
    runHook preInstall

    install -Dm644 $src $out/share/paceman-tracker/paceman-tracker.jar

    makeWrapper ${lib.getExe java} $out/bin/paceman-tracker \
        --add-flags "-jar $out/share/paceman-tracker/paceman-tracker.jar"

    runHook postInstall
  '';

  meta = {
    description = "Standalone application to track and upload runs to PaceMan.gg";
    homepage = "https://github.com/PaceMan-MCSR/PaceMan-Tracker";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
    mainProgram = "paceman-tracker";
  };
})
