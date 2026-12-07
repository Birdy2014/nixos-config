{
  buildNpmPackage,
  fetchFromGitHub,
  nodejs_24,
  node-gyp,
}:

buildNpmPackage {
  pname = "improtheater-frankfurt";
  version = "2026-12-07";

  src = fetchFromGitHub {
    owner = "Birdy2014";
    repo = "improtheater-frankfurt.de";
    rev = "b62d3d75e6054ef5b65fe25da2ec0813fd5b5d92";
    hash = "sha256-LtFK/TD+dG7w8y7Y2nIZEI2G6qj8jCH0umaV2u7e7+A=";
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
