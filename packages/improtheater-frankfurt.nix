{
  buildNpmPackage,
  fetchFromGitHub,
  nodejs_24,
  node-gyp,
}:

buildNpmPackage {
  pname = "improtheater-frankfurt";
  version = "2026-12-19";

  src = fetchFromGitHub {
    owner = "Birdy2014";
    repo = "improtheater-frankfurt.de";
    rev = "2b0b44513ae85c3b391b97956c4df108e3044333";
    hash = "sha256-Vphie1iYR4BukMts3Aya/N/8y71P/UJh2k1O2usADYc=";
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
