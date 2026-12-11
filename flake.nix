{
  description = "hutao's desktop: Hyprland with caelestia, and the desktop apps' config";

  inputs = {
    # Its nixpkgs and home-manager are this flake's too: one home, built once.
    # Locked to a revision: a push there needs `nix flake update dotfiles-term`.
    dotfiles-term.url = "git+https://git.hu-tao.dev/hutao/dotfiles-term?ref=main";
  };

  outputs =
    { self, dotfiles-term }:
    let
      system = "x86_64-linux";
      pkgs = dotfiles-term.inputs.nixpkgs.legacyPackages.${system};
      inherit (pkgs) lib;
      term = dotfiles-term.lib;

      termRoles = [
        "base"
        "identity"
        "agents"
        "secrets"
        "kitty"
      ];

      # dotfiles-term's roles plus these, in one home-manager generation:
      # home-manager keeps one per user, so a second switch would delete the
      # first one's links.
      mkHome =
        roles:
        term.mkHome {
          username = "hutao";
          homeDirectory = "/home/hutao";
          roles = termRoles ++ roles;
          modules = [
            ./modules
            {
              _module.args = {
                termFiles = term.files;
                termSrc = dotfiles-term;
              };
            }
          ];
        };

      homes = {
        # The apps' config on any desktop (KDE here, today).
        workstation = mkHome [ "apps" ];
        # A Hyprland + caelestia session as well.
        hyprland = mkHome [
          "hyprland"
          "apps"
        ];
      };

      switch = term.mkSwitch "dotfiles-desktop-switch" homes.workstation;
      switchHyprland = term.mkSwitch "dotfiles-desktop-switch-hyprland" homes.hyprland;

      lintTools = with pkgs; [
        pre-commit
        nixfmt
        statix
        deadnix
        shellcheck
      ];
    in
    {
      homeConfigurations = homes;

      apps.${system} = {
        # nix run .#switch -- the terminal and the desktop apps, in one switch.
        switch = {
          type = "app";
          program = lib.getExe switch;
        };
        # nix run .#switch-hyprland -- the same plus the Hyprland session.
        switch-hyprland = {
          type = "app";
          program = lib.getExe switchHyprland;
        };
      };

      checks.${system} = {
        inherit switch switchHyprland;
        workstation = homes.workstation.activationPackage;
        hyprland = homes.hyprland.activationPackage;

        # Every template renders against the palette: each placeholder is a
        # palette key, so a typo fails here instead of leaving @key@ in a config.
        templates =
          pkgs.runCommand "dotfiles-desktop-templates"
            {
              nativeBuildInputs = [
                pkgs.jq
                pkgs.bash
              ];
            }
            ''
              export HOME=$TMPDIR XDG_CONFIG_HOME=$TMPDIR/config XDG_STATE_HOME=$TMPDIR/state
              mkdir -p $XDG_CONFIG_HOME/term-colors/templates
              cp ${dotfiles-term}/palette/scheme.json $XDG_CONFIG_HOME/term-colors/
              cp ${self}/home/*/.config/term-colors/templates/* $XDG_CONFIG_HOME/term-colors/templates/
              bash ${dotfiles-term}/home/base/.local/bin/term-colors-apply --force 2>err
              if [ -s err ]; then cat err; exit 1; fi
              ! grep -rnE '@[A-Za-z0-9_]+(\.(hex|rgb))?@' $XDG_STATE_HOME/term-colors
              touch $out
            '';

        # Hyprland's config is Lua: a syntax error is a desktop with no binds.
        lua = pkgs.runCommand "dotfiles-desktop-lua" { nativeBuildInputs = [ pkgs.lua ]; } ''
          for f in $(find ${self}/home -name '*.lua'); do luac -p "$f"; done
          touch $out
        '';
      };

      devShells.${system} = {
        default = pkgs.mkShell { packages = lintTools; };
        # What CI and the pre-commit hooks run in.
        ci = pkgs.mkShell { packages = lintTools; };
      };

      formatter.${system} = pkgs.nixfmt;
    };
}
