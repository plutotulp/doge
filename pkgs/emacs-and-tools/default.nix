{ pkgs, emacs, lib, buildEnv }:

let

  name = "emacs-and-tools-${version}";
  
  version = emacs.version;

  emacsPkg = pkgs.callPackage ./emacs.nix {
    inherit emacs;
  };

  toolPkgs = with pkgs; [
    aspell
    aspellDicts.br
    aspellDicts.en
    aspellDicts.nb

    # dart-mode
    dart

    # dhall
    dhall
    dhall-json
    #dhall-lsp-server # 2023-09-23 marked as broken in unstable

    # elm-mode
    elmPackages.elm
    elmPackages.elm-format

    # godot game engine # 2024-12-12 gone
    #gdtoolkit

    # go-mode (w/lsp)
    go
    gopls

    # haskell-mode, though usually using some nix-shell version
    # instead
    cabal-install
    (ghc.withPackages (
      p: with p; [
        # Note that you still need SuperCollider with sc3-plugins and
        # SuperDirt in order to make music with tidal.
        tidal
      ]
    ))
    haskell-language-server
    cabal2nix
    ghcid
    hlint

    # Emacs uses its "convert" program internally for e.g. creating
    # thumbnails for image-dired.
    imagemagick

    # magit
    git

    # rust-mode, flycheck-rust, cargo
    cargo
    rustc
    rustfmt
    rust-analyzer
    clippy

    # Schemes
    racket
    # chez # 2024-06-11 marked as broken
    # chez-matchable
    # chez-scmutils

    # R-lang. Mostly for plotting with ggplot2.
    R

    # gleam
    erlang
    rebar3
    gleam

    # shell / bash
    shellcheck

    # tex / latex. Mostly for org-mode exports.
    (texlive.combine {
      inherit (texlive) scheme-full;
    })

    # helm-rg
    ripgrep

    # For org-roam (currently not enabled) and code blocks in
    # org-mode.
    sqlite

    # For Openoffice (Libreoffice) exports
    zip

    # System commands
    coreutils-full
    dool
    findutils
    gawk
    gdb
    gnugrep
    gnuplot
    gnused
    less
    # nix
    openssh
    procps
    # sudo
    unzip
  ];

  env = buildEnv {
    name = name;
    paths = lib.singleton emacsPkg ++ toolPkgs;
  };

in
env
