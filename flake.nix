{
  description = "Temporarily hot-reload home-manager config files";

  nixConfig = {
    extra-substituters = [ "https://hot-manager.cachix.org" ];
    extra-trusted-public-keys = [
      "hot-manager.cachix.org-1:1VYCxC2dz8L9M1Bi+FbolzS5mB2t6N+ycQ7vlgaiz/Q="
    ];
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    rust-overlay.url = "github:oxalica/rust-overlay";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      nixpkgs,
      rust-overlay,
      flake-utils,
      ...
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        overlays = [ (import rust-overlay) ];
        pkgs = import nixpkgs {
          inherit system overlays;
        };

        hot-manager = pkgs.rustPlatform.buildRustPackage {
          pname = "hot-manager";
          version = "0.1.0";

          src = pkgs.lib.cleanSource ./.;

          cargoLock.lockFile = ./Cargo.lock;

          meta = {
            description = "Temporarily hot-reload home-manager config files";
            homepage = "https://github.com/Xarwex/hot-manager";
            license = pkgs.lib.licenses.mit;
            mainProgram = "hot-manager";
            platforms = pkgs.lib.platforms.unix;
          };
        };
      in
      {
        packages = {
          default = hot-manager;
          inherit hot-manager;
        };

        # So `nix flake check` actually builds the package instead of only
        # evaluating it. CI relies on this.
        checks = {
          default = hot-manager;
        };

        formatter = pkgs.nixfmt;

        devShells.default = pkgs.mkShell {
          buildInputs = [
            (pkgs.rust-bin.stable.latest.default.override {
              extensions = [
                "rust-src"
                "rust-analyzer"
              ];
            })
          ];
        };
      }
    );
}
