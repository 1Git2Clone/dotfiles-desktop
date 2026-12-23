{
  description = "hutao's desktop: Hyprland with caelestia, and the desktop apps' config";

  inputs = {
    # Its nixpkgs and home-manager are this flake's too: one home, built once.
    # Locked to a revision: a push there needs `nix flake update dotfiles-term`.
    dotfiles-term.url = "git+https://git.hu-tao.dev/hutao/dotfiles-term?ref=main";

    # Private, someone else's art: wallpapers, cursors, folder icons. Only the
    # assets role reads it, and CI swaps in ci/assets-stub, so this repo still
    # builds without a token. A push there needs `nix flake update dotfiles-assets`.
    dotfiles-assets = {
      url = "git+https://git.hu-tao.dev/hutao/dotfiles-assets?ref=main";
      flake = false;
    };
  };

  outputs =
    {
      self,
      dotfiles-term,
      dotfiles-assets,
    }:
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
        "ghostty"
      ];

      # dotfiles-term's roles plus these, in one home-manager generation:
      # home-manager keeps one per user, so a second switch would delete the
      # first one's links.
      # Any home of dotfiles-term's roles and these. An importer (nixos-dotfiles)
      # names every role itself and adds its own modules and nixpkgs.
      mkHome =
        {
          roles,
          modules ? [ ],
          username ? "hutao",
          homeDirectory ? "/home/${username}",
          pkgs ? null,
        }:
        term.mkHome (
          {
            inherit username homeDirectory roles;
            modules = [
              ./modules
              {
                _module.args = {
                  termFiles = term.files;
                  termSrc = dotfiles-term;
                  assets = dotfiles-assets;
                };
              }
            ]
            ++ modules;
          }
          // lib.optionalAttrs (pkgs != null) { inherit pkgs; }
        );

      homeOf = roles: mkHome { roles = termRoles ++ roles; };

      homes = {
        # The apps' config on any desktop (KDE here, today).
        workstation = homeOf [
          "apps"
          "peripherals"
          "assets"
        ];
        # A Hyprland + caelestia session as well.
        hyprland = homeOf [
          "hyprland"
          "apps"
          "peripherals"
          "assets"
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

      lib = {
        inherit mkHome termRoles;
        inherit (term) mkSwitch;
      };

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

        # Every template renders against the palette and style: each
        # placeholder is a key of one, so a typo fails here instead of leaving
        # @key@ in a config.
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
              cp ${dotfiles-term}/palette/style.json $XDG_CONFIG_HOME/term-colors/style.defaults.json
              cp ${self}/home/*/.config/term-colors/templates/* $XDG_CONFIG_HOME/term-colors/templates/
              bash ${dotfiles-term}/home/base/.local/bin/term-colors-apply --force 2>err
              if [ -s err ]; then cat err; exit 1; fi
              ! grep -rnE '@[A-Za-z0-9_]+(\.(hex|rgb))?@' $XDG_STATE_HOME/term-colors
              touch $out
            '';

        # The two hooks that edit files they do not own, against fixtures.
        hooks =
          pkgs.runCommand "dotfiles-desktop-hooks"
            {
              nativeBuildInputs = [
                pkgs.jq
                pkgs.gawk
                pkgs.procps
                pkgs.python3
                # flock, in hooks.d/g502.
                pkgs.util-linux
              ];
            }
            ''
              export HOME=$TMPDIR XDG_CONFIG_HOME=$TMPDIR/config XDG_STATE_HOME=$TMPDIR/state XDG_RUNTIME_DIR=$TMPDIR/run
              mkdir -p $XDG_CONFIG_HOME/solaar $XDG_STATE_HOME/term-colors $XDG_RUNTIME_DIR/hypr/sig
              palette=${dotfiles-term}/palette/scheme.json

              # g502: the G502's block gets 8 colours and LED control; another
              # device's block is left alone; a second run changes nothing.
              printf -- '- 1.1.20\n- _NAME: G502 X PLUS\n  per-key-lighting: {1: 0}\n  rgb_control: false\n- _NAME: Other Keyboard\n  per-key-lighting: {1: 0}\n  rgb_control: false\n' \
                > $XDG_CONFIG_HOME/solaar/config.yaml
              bash ${self}/home/peripherals/.config/term-colors/hooks.d/g502 $palette
              awk '/^- _NAME: G502/,/^- _NAME: Other/' $XDG_CONFIG_HOME/solaar/config.yaml > g502
              grep -qE '^  per-key-lighting: \{1: [0-9]+(, [0-9]: [0-9]+){7}\}$' g502
              grep -qx '  rgb_control: true' g502
              awk '/^- _NAME: Other/,0' $XDG_CONFIG_HOME/solaar/config.yaml | grep -qx '  per-key-lighting: {1: 0}'
              cp $XDG_CONFIG_HOME/solaar/config.yaml once
              bash ${self}/home/peripherals/.config/term-colors/hooks.d/g502 $palette
              cmp once $XDG_CONFIG_HOME/solaar/config.yaml

              # kdeglobals: untouched with no Hyprland running; with one, the
              # colour keys merged in and every other key kept.
              printf '[General]\nfont=Sans,10\nColorScheme=Breeze\n\n[KDE]\nLookAndFeelPackage=x\n\n[Colors:View]\nBackgroundNormal=1,2,3\nOther=4,5,6\n' > $XDG_CONFIG_HOME/kdeglobals
              printf '[General]\nColorScheme=hu-tao\n[Colors:View]\nBackgroundNormal=7,8,9\n[Colors:Window]\nBackgroundNormal=10,11,12\n' > $XDG_STATE_HOME/term-colors/kdeglobals
              cp $XDG_CONFIG_HOME/kdeglobals plasma
              bash ${self}/home/hyprland/.config/term-colors/hooks.d/kdeglobals $palette
              cmp plasma $XDG_CONFIG_HOME/kdeglobals
              python3 -c 'import socket,sys; socket.socket(socket.AF_UNIX).bind(sys.argv[1])' $XDG_RUNTIME_DIR/hypr/sig/.socket.sock
              bash ${self}/home/hyprland/.config/term-colors/hooks.d/kdeglobals $palette
              k=$XDG_CONFIG_HOME/kdeglobals
              grep -qx 'font=Sans,10' $k
              grep -qx 'LookAndFeelPackage=x' $k
              grep -qx 'ColorScheme=hu-tao' $k
              ! grep -qx 'ColorScheme=Breeze' $k
              grep -qx 'BackgroundNormal=7,8,9' $k
              grep -qx 'Other=4,5,6' $k
              grep -qx '\[Colors:Window\]' $k
              grep -qx 'BackgroundNormal=10,11,12' $k

              # fonts: caelestia's shell.json gets the style's families, and
              # keeps every other key; without the file it is left absent.
              printf '{"font":"F A","fontMono":"M B","fontSize":11}' > style
              bash ${self}/home/hyprland/.config/term-colors/hooks.d/fonts $palette style
              [ ! -e $XDG_CONFIG_HOME/caelestia/shell.json ]
              mkdir -p $XDG_CONFIG_HOME/caelestia
              printf '{"bar":{"x":1},"appearance":{"font":{"headline":{"large":{"size":24}}}}}' > $XDG_CONFIG_HOME/caelestia/shell.json
              bash ${self}/home/hyprland/.config/term-colors/hooks.d/fonts $palette style
              mkdir -p $XDG_CONFIG_HOME/qtengine
              printf '{"theme":{"style":"Darkly","font":{"family":"Sans Serif","size":12,"weight":-1},"fontFixed":{"family":"Monospace","size":12}}}' > $XDG_CONFIG_HOME/qtengine/config.json
              bash ${self}/home/hyprland/.config/term-colors/hooks.d/fonts $palette style
              jq -e '.theme.style == "Darkly" and .theme.font.family == "F A" and .theme.font.size == 11
                and .theme.font.weight == -1 and .theme.fontFixed.family == "M B" and .theme.fontFixed.size == 11' $XDG_CONFIG_HOME/qtengine/config.json
              jq -e '.bar.x == 1 and .appearance.font.headline.large.size == 24
                and .appearance.font.headline.family == "F A" and .appearance.font.clock == "F A"
                and .appearance.font.mono.family == "M B" and .appearance.font.scale == 1.1' $XDG_CONFIG_HOME/caelestia/shell.json
              # browser-chrome-apply: every profile in profiles.ini (relative or
              # absolute) gets the link and the pref; a profile's own
              # userChrome.css is moved aside; user.js keeps its other prefs;
              # a second run changes nothing.
              share=$HOME/.local/share/dotfiles-desktop
              mkdir -p $share $XDG_CONFIG_HOME/floorp/a.default/chrome $TMPDIR/abs.profile
              echo '#x {}' > $share/userChrome.css
              printf '[General]\nVersion=2\n\n[Profile0]\nName=a\nIsRelative=1\nPath=a.default\n\n[Profile1]\nName=b\nIsRelative=0\nPath=%s\n\n[Install1]\nDefault=a.default\n' \
                $TMPDIR/abs.profile > $XDG_CONFIG_HOME/floorp/profiles.ini
              echo 'mine {}' > $XDG_CONFIG_HOME/floorp/a.default/chrome/userChrome.css
              echo 'user_pref("a", 1);' > $XDG_CONFIG_HOME/floorp/a.default/user.js
              bash ${self}/home/apps/.local/bin/browser-chrome-apply
              bash ${self}/home/apps/.local/bin/browser-chrome-apply
              for p in $XDG_CONFIG_HOME/floorp/a.default $TMPDIR/abs.profile; do
                [ "$(readlink $p/chrome/userChrome.css)" = $share/userChrome.css ]
                [ "$(grep -c legacyUserProfileCustomizations $p/user.js)" = 1 ]
              done
              grep -qx 'mine {}' $XDG_CONFIG_HOME/floorp/a.default/chrome/userChrome.css.pre-dotfiles-desktop
              grep -qxF 'user_pref("a", 1);' $XDG_CONFIG_HOME/floorp/a.default/user.js
              [ "$(ls $XDG_CONFIG_HOME/floorp/a.default/chrome | wc -l)" = 2 ]

              # spicetify-apply: finds Spotify through the spotify on PATH (a
              # link into its own directory, as NixOS's is), past the launcher
              # in ~/.local/bin, and copies that Apps to patch.
              mkdir -p $TMPDIR/sp/pkg/Apps $TMPDIR/sp/bin $HOME/.local/bin $XDG_CONFIG_HOME/spotify
              mkdir -p $XDG_CONFIG_HOME/spicetify/{Themes/caelestia,Extensions,CustomApps/marketplace}
              touch $TMPDIR/sp/pkg/Apps/xpui.spa $TMPDIR/sp/pkg/v8_context_snapshot.bin $XDG_CONFIG_HOME/spotify/prefs \
                $XDG_CONFIG_HOME/spicetify/Themes/caelestia/{user.css,theme.js} $XDG_CONFIG_HOME/spicetify/Extensions/hutao-settings.js
              printf '#!/bin/sh\n' > $TMPDIR/sp/pkg/spotify
              ln -s $TMPDIR/sp/pkg/spotify $TMPDIR/sp/bin/spotify
              cp ${self}/home/apps/.local/bin/spotify $HOME/.local/bin/spotify
              printf '#!/bin/sh\necho "$*" >> %s\n' $TMPDIR/sp/calls > $TMPDIR/sp/bin/spicetify
              chmod +x $TMPDIR/sp/pkg/spotify $TMPDIR/sp/bin/spicetify $HOME/.local/bin/spotify
              PATH=$HOME/.local/bin:$TMPDIR/sp/bin:$PATH bash ${self}/home/apps/.local/bin/spicetify-apply
              [ -f $HOME/.local/share/spotify-spicetify/Apps/xpui.spa ]
              [ "$(readlink $HOME/.local/share/spotify-spicetify/v8_context_snapshot.bin)" = $(readlink -f $TMPDIR/sp/pkg)/v8_context_snapshot.bin ]
              grep -q 'backup apply' $TMPDIR/sp/calls
              touch $out
            '';

        # Hyprland's config is Lua: a syntax error is a desktop with no binds.
        lua = pkgs.runCommand "dotfiles-desktop-lua" { nativeBuildInputs = [ pkgs.lua ]; } ''
          for f in $(find ${self}/home -name '*.lua'); do luac -p "$f"; done
          touch $out
        '';
      };

      devShells.${system} = {
        default = pkgs.mkShell { packages = lintTools ++ [ pkgs.mdbook ]; };
        # What CI and the pre-commit hooks run in; mdbook builds docs/.
        ci = pkgs.mkShell { packages = lintTools ++ [ pkgs.mdbook ]; };
      };

      formatter.${system} = pkgs.nixfmt;
    };
}
