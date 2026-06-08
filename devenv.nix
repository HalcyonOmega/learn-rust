{
  pkgs,
  lib,
  ...
}:

let
  workshopRunner = pkgs.stdenvNoCC.mkDerivation rec {
    pname = "workshop-runner";
    version = "0.2.5";

    src = pkgs.fetchurl {
      url = "https://github.com/mainmatter/rust-workshop-runner/releases/download/v${version}/workshop-runner-x86_64-unknown-linux-gnu.tar.xz";
      hash = "sha256-Pi3o50XYf3Wyo3QN0wLvm6K3rvcj+HqcgQ7217STrnc=";
    };

    nativeBuildInputs = lib.optionals pkgs.stdenv.hostPlatform.isLinux [
      pkgs.autoPatchelfHook
    ];

    buildInputs = lib.optionals pkgs.stdenv.hostPlatform.isLinux [
      pkgs.stdenv.cc.cc.lib
      pkgs.glibc
    ];

    dontConfigure = true;
    dontBuild = true;

    installPhase = ''
      runHook preInstall

      install -Dm755 wr "$out/bin/wr"
      install -Dm644 README.md "$out/share/doc/${pname}/README.md"
      install -Dm644 LICENSE-APACHE "$out/share/licenses/${pname}/LICENSE-APACHE"
      install -Dm644 LICENSE-MIT "$out/share/licenses/${pname}/LICENSE-MIT"

      runHook postInstall
    '';

    meta = {
      description = "CLI to guide and verify Rust workshop exercises";
      homepage = "https://mainmatter.github.io/rust-workshop-runner/";
      license = with lib.licenses; [
        asl20
        mit
      ];
      mainProgram = "wr";
      platforms = [ "x86_64-linux" ];
    };
  };
in
{
  # https://devenv.sh/basics/
  env.RUST_BACKTRACE = "1";

  # https://devenv.sh/packages/
  packages = [
    pkgs.bacon
    pkgs.cargo-edit
    pkgs.cargo-expand
    pkgs.cargo-nextest
    pkgs.cargo-watch
    pkgs.git
    pkgs.llvmPackages.lldb
    pkgs.mdbook
    pkgs.openssl
    pkgs.pkg-config
    pkgs.rust-analyzer
    pkgs.taplo
    workshopRunner
  ];

  # https://devenv.sh/languages/
  languages.rust.enable = true;

  # https://devenv.sh/processes/
  # processes.dev.exec = "${lib.getExe pkgs.watchexec} -n -- ls -la";

  # https://devenv.sh/services/
  # services.postgres.enable = true;

  # https://devenv.sh/scripts/
  scripts.check.exec = ''
    cargo check --workspace
  '';

  scripts.test.exec = ''
    cargo nextest run --workspace
  '';

  scripts.watch.exec = ''
    bacon
  '';

  # https://devenv.sh/basics/
  enterShell = ''
    echo "Rust development environment ready."
    echo "Use 'wr' to run the workshop runner."
    rustc --version
    cargo --version
    wr --version
  '';

  # https://devenv.sh/tasks/
  # tasks = {
  #   "myproj:setup".exec = "mytool build";
  #   "devenv:enterShell".after = [ "myproj:setup" ];
  # };

  # https://devenv.sh/tests/
  enterTest = ''
    rustc --version
    cargo --version
    wr --version
  '';

  # https://devenv.sh/git-hooks/
  # git-hooks.hooks.shellcheck.enable = true;

  # See full reference at https://devenv.sh/reference/options/
}
