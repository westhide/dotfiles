{ pkgs, opts, ... }:

{
  environment.systemPackages = with pkgs; [
    buildah
    docker-compose
    k3s
  ];

  environment.sessionVariables = {
    KUBECONFIG = "/home/${opts.username}/.kube/config";
  };

  services.k3s = {
    enable = true;
    role = "server";
    extraFlags = "";
  };

  systemd.services.k3s.enable = false;

  virtualisation = {
    containers = {
      enable = true;
      containersConf = {
        settings = {
          engine.compose_warning_logs = false;
          containers = {
            log_driver = "k8s-file";
            log_size_max = 524288000; # 500M
          };
        };
      };
      storage.rootful.settings.storage = {
        graphroot = "/ext/podman";
      };
    };
    podman = {
      enable = true;
      dockerCompat = true;
      autoPrune.enable = true;
      defaultNetwork.settings = {
        dns_enabled = true;
      };
    };
  };
}
