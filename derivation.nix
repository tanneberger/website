{ lib, stdenv, nodejs, pnpm, pnpmConfigHook, fetchPnpmDeps }:

let
  manifest = lib.importJSON ./package.json;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "website";
  inherit (manifest) version;

  src = lib.cleanSourceWith {
    filter = name: type: ((!lib.hasSuffix ".nix" name) && (builtins.dirOf name) != "node_modules");
    src = lib.cleanSource ./.;
  };
  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs) pname version src;
    fetcherVersion = 5;
    hash = "sha256-onsTzRZa2SzYyzZ3gg6sT7jizPgLDa4p2qPiaaXB9ng="; # Clear temporarily to get the new hash
  };
  nativeBuildInputs = [
    nodejs
    pnpm
    pnpmConfigHook
  ];

  buildPhase = ''
    runHook preBuild
    pnpm run build
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p $out/html
    cp -r ./dist/tanneberger/browser/* $out/html
    runHook postInstall
  '';
})
