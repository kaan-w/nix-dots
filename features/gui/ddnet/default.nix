{
  name = "ddnet";

  home = { pkgs, lib, ... }: let
    ddnet_dir = if pkgs.stdenv.hostPlatform.isLinux then
      ".local/share/ddnet"
    else
      "Library/Application Support/DDNet";
  in {
    home.packages = [
      (pkgs.taterclient-ddnet.overrideAttrs (new: old: {
        pname = "taterclient-ddnet";
        version = "10.9.0";

        src = pkgs.fetchFromGitHub {
          owner = "TaterClient";
          repo = "TClient";
          tag = "V${new.version}";
          hash = "sha256-QlLxY1k9S9mvRJ0LL7/jpBfIn638eEEnQQ6tKvT/MJY=";
        };

        cargoDeps = pkgs.rustPlatform.fetchCargoVendor {
          inherit (new) pname src version;
          hash = "sha256-n+1SlgmjSe0ul/iuK3kjTGSvyYwdxwcRrCAnZyavZA8=";
        };

        cmakeFlags = old.cmakeFlags ++ [
          (lib.cmakeBool "SERVER" true)
        ] ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
          (lib.cmakeBool "DISCORD" true)
          "-DDISCORDSDK_LIBRARY=${pkgs.discord-gamesdk}/lib/discord_game_sdk.so"
          "-DDISCORDSDK_INCLUDEDIR=${pkgs.discord-gamesdk.dev}/lib/include"
        ];

        postInstall = old.postInstall + lib.optionalString pkgs.stdenv.hostPlatform.isDarwin ''
          contents="$out/Applications/TClient.app/Contents"
          mkdir -p "$contents/MacOS" "$contents/Resources"

          sed \
            -e "s/\''${CLIENT_EXECUTABLE}/TaterClient-DDNet/" \
            -e "s/\''${PROJECT_VERSION}/${new.version}/" \
            -e "s/org\.DDNetClient\.app/org.TClient.app/" \
            "$src/other/bundle/client/Info.plist.in" > "$contents/Info.plist"

          cp "$src/other/bundle/client/PkgInfo" "$contents/PkgInfo"
          cp "$src/other/icons/DDNet.icns" "$contents/Resources/TaterClient-DDNet.icns"

          mv "$out/bin/TaterClient-DDNet" "$contents/MacOS/TaterClient-DDNet"
          ln -s "$contents/MacOS/TaterClient-DDNet" "$out/bin/TaterClient-DDNet"

          mv "$out/bin/DDNet-Server" "$contents/MacOS/DDNet-Server"
          ln -s "$contents/MacOS/DDNet-Server" "$out/bin/DDNet-Server"
        '';
      }))
    ];

    home.file = let
      akka2 = pkgs.fetchurl {
        url = "https://teedata.net/databasev2/entities/akka2/akka2.png";
        hash = "sha256-t+7Ns73CSnHAxwSOJYCfRtmmKZbCUzNpVND2eOmkpos=";
      };

      kiri = pkgs.fetchurl {
        url = "https://teedata.net/databasev2/gameskins/kiri/kiri.png";
        hash = "sha256-p4eJvi4EL6VfoFY91MPwdp3SJkekz1vWFJZeZWA9tVc=";
      };

      schichimiya = pkgs.fetchurl {
        url = "https://teedata.net/databasev2/emoticons/schichimiya/schichimiya.png";
        hash = "sha256-aTP60Z0LrRLgQ3QwBpl9EKd7aqnyNRkqpci9uaBdmak=";
      };

      silhouette_particles = pkgs.fetchurl {
        url = "https://teedata.net/databasev2/particles/silhouette_particles/silhouette_particles.png";
        hash = "sha256-wVaUnEn43+Dm0HfoXrSb+dD8m8csCt/HRqHHKpFfkA4=";
      };
    in {
      # https://ddnet.org/settingscommands/#server-settings
      # https://github.com/ddnet/ddnet/blob/master/data/autoexec_server.cfg
      "${ddnet_dir}/autoexec_client.cfg".source = ./cfg/autoexec_client.cfg;
      "${ddnet_dir}/myServerconfig.cfg".source = ./cfg/myServerconfig.cfg;

      "${ddnet_dir}/assets/entities/akka2.png".source = akka2;
      "${ddnet_dir}/assets/game/kiri.png".source = kiri;
      "${ddnet_dir}/assets/emoticons/schichimiya.png".source = schichimiya;
      "${ddnet_dir}/assets/particles/silhouette_particles.png".source = silhouette_particles;
    };

    home.activation.ddnetSettings = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      ddnet_dir="$HOME/${ddnet_dir}"

      $DRY_RUN_CMD mkdir -p "$ddnet_dir"

      if [[ ! -e "$ddnet_dir/settings_ddnet.cfg" ]]; then
        $DRY_RUN_CMD cp ${./cfg/settings_ddnet.cfg} "$ddnet_dir/settings_ddnet.cfg"
      fi

      if [[ ! -e "$ddnet_dir/settings_tclient.cfg" ]]; then
        $DRY_RUN_CMD cp ${./cfg/settings_tclient.cfg} "$ddnet_dir/settings_tclient.cfg"
      fi
    '';
  };

  nixos = {
    networking.firewall.allowedUDPPortRanges = [
      { from =  8303; to = 8310; }
    ];

    services.libretranslate = {
      enable = true;
    };

    custom.persist = {
      root.directories = [
        "/var/lib/libretranslate"
      ];

      home.directories = [
        ".local/share/ddnet"
      ];
    };
  };
}
