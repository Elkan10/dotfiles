{...}: {
    flake.nixosModules.ollama = {pkgs, config, ...}: {
        services.ollama = {
            enable = true;
            package = pkgs.ollama-rocm;
            environmentVariables = {
                OLLAMA_CONTEXT_LENGTH = "32768";
                OLLAMA_FLASH_ATTENTION = "1";
                OLLAMA_KV_CACHE_TYPE = "q8_0";
            };
            host = "127.0.0.1"; 
            port = 11434;
        };

        services.nginx = {
            enable = true;

            # the build-time config check fails because the include file only exists at runtime
            validateConfigFile = false;

            mapHashBucketSize = 128;

            appendHttpConfig = ''
                map $http_authorization $ollama_authorized {
                    default 0;
                    include ${config.age.secrets.ollama-key.path};
                }
            '';

            virtualHosts."elkan.0fg.co" = {
                enableACME = true;
                forceSSL = true;
                locations."/api/" = {
                    proxyPass = "http://127.0.0.1:11434";
                    extraConfig = ''
                        if ($ollama_authorized = 0) {
                            add_header WWW-Authenticate 'Bearer' always;
                            return 401;
                        }
                        proxy_buffering off;
                        proxy_read_timeout 600s;
                    '';
                };
            };
        };       

        # Enable ACME for Let's Encrypt certificates
        security.acme = {
            acceptTerms = true;
            defaults.email = "elvis.antti@proton.me";
        };

        networking.firewall.allowedTCPPorts = [ 80 443 ];
    };
}
