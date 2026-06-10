{
  description = "bazel_stardoc_no_cc_toolchain development environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  };

  outputs = { nixpkgs, ... }:
    let
      supportedSystems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      forAllSystems = nixpkgs.lib.genAttrs supportedSystems;
    in
    {
      devShells = forAllSystems (system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          build = import ./bazel.nix { inherit pkgs; };
        in
        {
          default = pkgs.mkShell {
            packages = build.packages ++ (with pkgs; [
              prek
            ]);

            env = build.env;

            shellHook = ''
              export SSL_CERT_FILE="${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt"

              # Materialize the sandbox flags where the workspaces' .bazelrc
              # try-import them; see bazel.nix.
              repo_root="$(git rev-parse --show-toplevel 2>/dev/null || echo "$PWD")"
              install -m 0644 ${build.bazelrcSandbox} "$repo_root/.bazelrc.sandbox"
              install -m 0644 ${build.bazelrcSandbox} "$repo_root/docs/.bazelrc.sandbox"

              prek install --prepare-hooks --quiet
            '';
          };
        }
      );
    };
}
