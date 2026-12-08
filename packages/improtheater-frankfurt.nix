{
  buildNpmPackage,
  fetchFromGitHub,
  nodejs_24,
  node-gyp,
}:

buildNpmPackage {
  pname = "improtheater-frankfurt";
  version = "2026-12-08";

  src = fetchFromGitHub {
    owner = "Birdy2014";
    repo = "improtheater-frankfurt.de";
    rev = "1b6b98bb6ba28de17ce6aac507c8a9dea5c6c1e7";
    hash = "sha256-87J4Cm/t47j+Z6Kf9q04Lg83UXDG2K8NQ7NgfOlMOL4=";
  };

  npmDepsHash = "sha256-X3iypQ3gNXVWgwcU1HiUlXQfGD7zEhwHuavA5Da1Fss=";

  nativeBuildInputs = [
    # for sharp
    node-gyp
  ];

  nodejs = nodejs_24;

  npmInstallFlags = [ "--build-from-source" ];
  makeCacheWritable = true;
}
