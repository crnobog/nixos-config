{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  agent = config.users.users.agent-codex;
  codex = inputs.nixpkgs-unstable.legacyPackages.${pkgs.stdenv.hostPlatform.system}.codex;
in
{
  users.groups.agent-codex = { };
  users.users.agent-codex = {
    isNormalUser = true;
    description = "Codex coding agent";
    group = "agent-codex";
    homeMode = "0700";
    hashedPassword = "!";
  };

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  # Keep the account local-only until a client key is provisioned.
  # Then allow SSH from Tailscale and the LAN without changing Rob's access.
  services.openssh.settings.AllowUsers = lib.optionals (agent.openssh.authorizedKeys.keys != [ ]) [
    "agent-codex@100.64.0.0/10"
    "agent-codex@fd7a:115c:a1e0::/48"
    "agent-codex@192.168.0.0/24"
  ];
  services.openssh.extraConfig = lib.mkAfter ''
    Match User agent-codex
      AuthorizedKeysFile /etc/ssh/authorized_keys.d/%u
      AllowAgentForwarding no
  '';

  home-manager.users.agent-codex = {
    home.stateVersion = "26.05";
    home.packages = [ codex ];
    programs.git = {
      enable = true;
      settings.user = {
        name = "Codex Agent";
        email = "agent-codex@localhost";
        useConfigOnly = true;
      };
    };
  };
}
