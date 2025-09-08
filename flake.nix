{
  description = "Dev flake for following 'From TCP to HTTP'";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable"; # pick a recent stable channel; adjust if you prefer
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { nixpkgs, flake-utils, ... }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs { inherit system; config = {}; };
      in
      {
        packages.default = pkgs.writeShellScript "enter-dev-shell" ''
          echo "Run: nix develop --impure .#dev --command bash"
          echo "Or: nix develop"
        '';

        devShells.default = pkgs.mkShell {
          name = "tcp-to-http-dev-shell";

          buildInputs = with pkgs; [
            # Languages & toolchains
            rustup            # get rust toolchain (you can pin via rustup)
            go_1_23           # pin golang to a stable release
            gopls             # Go language server for editors
            delve             # Go debugger
            nodejs            # node (useful for quick tooling)
            python310Full     # python for scripts/quick parsing tasks

            
    

            # cargo/rust tools
            cargo
            ripgrep           # search
            fd                # file finder
            jq                # json tooling

            # Networking / HTTP utilities
            curl
            openssl
            socat

            tcpdump
            iproute2

            # convenience / productivity
            git
            tmux
            direnv
            entr
            bat
            jq
            htop

            # Optional: docker for integration testing (uncomment if you use docker)
            # docker
            # docker-compose
          ];

          # Developer friendly environment: useful aliases and quick startup tips
          shellHook = ''
            echo "Welcome to tcp-to-http dev shell."
            echo "Useful aliases: "
            echo "  build-rust    -> cargo build (in rust project dir)"
            echo "  run-golang    -> go run main.go (in go project dir)"
            echo ""
            # helpful aliases (can be removed/changed)
            alias listen='nc -l 8080'
            alias httptest='curl -v http://localhost:8080'
            export CARGO_HOME=$HOME/.cargo
            export RUSTUP_HOME=$HOME/.rustup
          '';
        };

        # Optional: small helper package that prints quick usage
        packages."dev-info" = pkgs.stdenv.mkDerivation {
          name = "tcp-to-http-dev-info";
          buildInputs = [ pkgs.git pkgs.curl ];
          src = pkgs.lib.emptyDir;
          installPhase = ''
            mkdir -p $out/bin
            cat > $out/bin/info <<'EOF'
#!/usr/bin/env bash
echo "This flake provides a dev shell for the 'From TCP to HTTP' course."
echo "Start it via: nix develop --command bash"
echo "Tools available: rust, cargo, go, node, python, curl, nc, socat, tcpdump, gdb, lldb, and more."
EOF
            chmod +x $out/bin/info
          '';
        };
      });
}
  
