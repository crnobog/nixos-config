{
  config,
  pkgs,
  ...
}:
{
  imports = [
    ../../modules/common/nix.nix
    ../../modules/nixos
    ../../modules/nixos/users/agent-codex.nix
    ./hardware-configuration.nix
  ];

  # Add only public keys for clients that should be able to log in as the agent.
  users.users.agent-codex.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILPF7prJoRVMwRq7Gl5pGoYK3k+JhrX3fvZfBwXjqaY1 agent-codex@puck"
  ];

  my.cpp.enable = true;
  my.llmInference.sycl = true;

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelPackages = pkgs.linuxPackages_latest;
  boot.kernelParams = [ "i915.enable_guc=3" ];

  nixpkgs.config.allowUnfree = true;

  hardware.graphics.extraPackages = with pkgs; [
    intel-compute-runtime
    intel-compute-runtime.drivers
    intel-media-driver
    vpl-gpu-rt
  ];

  services.xserver.videoDrivers = [ "modesetting" ];

  environment.sessionVariables = {
    LIBA_DRIVER_NAME = "iHD";
  };

  system.stateVersion = "26.05";
}
