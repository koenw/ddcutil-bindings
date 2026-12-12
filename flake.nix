{
  description = "Rust bindings to (lib)ddcutil";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    naersk.url = "github:nix-community/naersk";
    fenix.url = "github:nix-community/fenix";
  };

  outputs = {
    self,
    nixpkgs,
    naersk,
    fenix,
    ...
  }: let
    name = "ddcutil-bindings";
    supportedSystems = ["x86_64-linux" "aarch64-linux"];
    forAllSystems = nixpkgs.lib.genAttrs supportedSystems;
    pkgsFor = forAllSystems (system:
      import nixpkgs {
        inherit system;
        overlays = [self.overlays.default];
      });
  in rec {
    overlays.default = final: prev: {
      ${name} = final.callPackage ./default.nix {inherit naersk;};
    };

    packages = forAllSystems (system: {
      "${name}" = pkgsFor.${system}.${name};
      doc = pkgsFor.${system}.callPackage ./doc.nix {inherit name naersk;};
      default = pkgsFor.${system}.${name};
    });

    checks = forAllSystems (system: {
      default = pkgsFor.${system}.callPackage ./checks.nix {inherit name naersk;};
    });

    devShells = forAllSystems (system: {
      default = pkgsFor.${system}.mkShell {
        inputsFrom = [packages.${system}.${name}];
        buildInputs = with pkgsFor.${system}; [
          just
          alejandra
          rustfmt
        ];
        LIBCLANG_PATH = "${pkgsFor.${system}.llvmPackages.libclang.lib}/lib";
        BINDGEN_EXTRA_CLANG_ARGS = "-I${pkgsFor.${system}.libc.dev}/include";
        shellHook = ''
          user_shell=$(getent passwd "$(whoami)" |cut -d: -f 7)
          exec "$user_shell"
        '';
      };
    });
  };
}
