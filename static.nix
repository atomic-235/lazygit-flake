{
  pkgs,
  ...
}:

# Built by CI, not by consumers: the resulting binary is published as the
# release asset that package.nix fetches.
let
  data = builtins.fromJSON (builtins.readFile ./version.json);
in
(pkgs.pkgsStatic.lazygit.override {
  # lazygit 0.68 requires a newer Go than pkgsStatic's default.
  buildGoModule = pkgs.pkgsStatic.buildGo127Module;
}).overrideAttrs (old: {
  version = data.version;

  src = pkgs.fetchFromGitHub {
    owner = "jesseduffield";
    repo = "lazygit";
    tag = "v${data.version}";
    hash = data.srcHash;
  };

  # nixpkgs pins this in the derivation, so it has to be restated for the
  # overridden version.
  ldflags = [
    "-X main.version=${data.version}"
    "-X main.buildSource=nix"
  ];
})
