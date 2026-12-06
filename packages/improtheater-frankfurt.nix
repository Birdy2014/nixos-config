{
  buildNpmPackage,
  fetchFromGitHub,
  nodejs_24,
  node-gyp,
}:

buildNpmPackage {
  pname = "improtheater-frankfurt";
  version = "2026-12-16";

  src = fetchFromGitHub {
    owner = "Birdy2014";
    repo = "improtheater-frankfurt.de";
    rev = "5d89e85da2b11fa2cb80f9a7df651a8b10ddaa3f";
    hash = "sha256-7NKfh+Pl3vRK7pofQgSQPhFp+scW8FgFPJHkZjlKzEE=";
  };

  npmDepsHash = "sha256-wU7ZzA3od2LwqRNuFhEkiWxEbo0fWpRJtg7rPBjvaH0=";

  nativeBuildInputs = [
    # for sharp
    node-gyp
  ];

  nodejs = nodejs_24;

  npmInstallFlags = [ "--build-from-source" ];
  makeCacheWritable = true;
}
