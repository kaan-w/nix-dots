{
  home = { pkgs, ... }: {
    programs.ghostty = {
      enable = true;
      enableZshIntegration = true;

      settings = {
        window-padding-x = 14;
        window-padding-y = "0,6";
        macos-titlebar-style = "hidden";
        confirm-close-surface = false;
        font-feature = "+zero";
        font-size = 16;

        shell-integration-features = "no-cursor";
        cursor-style = "block";
        cursor-color = "#ffffff";
        custom-shader = "shaders/cursor_warp.glsl";
      };
    };

    home.file = {
      ".config/ghostty/shaders/cursor_warp.glsl".source = pkgs.fetchurl {
        url = "https://raw.githubusercontent.com/sahaj-b/cursor-shaders/9ad9158a93c0de0c045e1c6b27df37da698bc8af/ghostty/cursor_warp.glsl";
        hash = "sha256-WJ9x9TfO6JCgfkCPE9Bi/32T3m2fdCyE5L3mEExdUfs=";
      };
    };
  };

  darwin_home = { pkgs, ... }: {
    programs.ghostty.package = pkgs.ghostty-bin;
  };
}
