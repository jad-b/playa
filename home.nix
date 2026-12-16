{
  config,
  pkgs,
  dotfilesRoot,
  ...
}:
let
  ln = src: config.lib.file.mkOutOfStoreSymlink src;
in
{
  imports = [
    ./tmux.nix
  ];
  home = {
    # This value determines the Home Manager release that your configuration is
    # compatible with. This helps avoid breakage when a new Home Manager release
    # introduces backwards incompatible changes.
    #
    # You should not change this value, even if you update Home Manager. If you
    # do want to update the value, then make sure to first check the Home
    # Manager release notes.
    stateVersion = "25.05"; # Please read the comment before changing.
    file = {
      ".bash_aliases".source = ln "${dotfilesRoot}/.bash_aliases";
      ".bash_profile".source = ln "${dotfilesRoot}/.bash_profile";
      ".bashrc".source = ln "${dotfilesRoot}/.bashrc";
      ".envrc".text = ''
        use nix
      '';
      ".gitconfig".source = ln "${dotfilesRoot}/.gitconfig";
      ".gitignore".source = ln "${dotfilesRoot}/.gitignore";
      ".inputrc".text = ''
        ## arrow up
        # "\e[A":history-search-backward
        "\C-p":history-search-backward
        ## arrow down
        # "\e[B":history-search-forward
        "\C-n":history-search-forward
      '';
      # ".tmux.conf".source = ln "${cfgs}/.tmux.conf";
    };

    # Home Manager can also manage your environment variables through
    # 'home.sessionVariables'. These will be explicitly sourced when using a
    # shell provided by Home Manager. If you don't want to manage your shell
    # through Home Manager then you have to manually source 'hm-session-vars.sh'
    # located at either
    #
    #  ~/.nix-profile/etc/profile.d/hm-session-vars.sh
    #
    # or
    #
    #  ~/.local/state/nix/profiles/profile/etc/profile.d/hm-session-vars.sh
    #
    # or
    #
    #  /etc/profiles/per-user/jdb/etc/profile.d/hm-session-vars.sh
    #
    sessionVariables = {
      EDITOR = "nvim";
    };
    # The home.packages option allows you to install Nix packages into your
    # environment.
    packages = with pkgs; [
      # apps
      spotify-player
      libreoffice-fresh
      obsidian
      proton-pass

      # fonts
      nerd-fonts.hasklug

      # programming
      cargo
      gcc
      go
      just
      nodejs

      # shell utilities
      age
      fzf
      gnupg
      jq
      ripgrep
      tree

      # system monitoring
      btop
      dnsutils
      iftop
      iotop
      nmap
      pciutils
      strace
      usbutils
      unzip
    ];
  };

  fonts.fontconfig.enable = true;
  xdg.enable = true;
  xdg.configFile."nvim".source = ln "${dotfilesRoot}/nvim.lazy";

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    sideloadInitLua = true;
    viAlias = true;
    vimAlias = true;
    withRuby = false;
    withPython3 = false;
  };
}
