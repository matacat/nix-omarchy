{
  description = "Omarchy - Base configuration flake";
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    hyprland.url = "github:hyprwm/Hyprland";
    nix-colors.url = "github:misterio77/nix-colors";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
  outputs = inputs @ {
    self,
    nixpkgs,
    hyprland,
    nix-colors,
    home-manager,
  }: {
    nixosModules = {
      default = {
        config,
        lib,
        pkgs,
        ...
      }: {
        imports = [
          (import ./modules/nixos/default.nix inputs)
        ];

        options.omarchy = (import ./config.nix lib).omarchyOptions;
        config = {
          nixpkgs.config.allowUnfree = true;
        };
      };
    };

    homeManagerModules = {
      default = {
        config,
        lib,
        pkgs,
        osConfig ? {},
        ...
      }: {
        imports = [
          nix-colors.homeManagerModules.default
          (import ./modules/home-manager/default.nix inputs)
        ];
        options.omarchy = (import ./config.nix lib).omarchyOptions;
        config = lib.mkIf (osConfig ? omarchy) {
          omarchy = osConfig.omarchy;
        };
      };
    };

    # Thêm cấu hình cho máy cụ thể
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";  # Thay bằng "aarch64-linux" nếu dùng ARM
      modules = [
        self.nixosModules.default
        home-manager.nixosModules.home-manager
        {
          # Cấu hình hệ thống
          networking.hostName = "nixos";  # Thay bằng hostname của bạn
          services.xserver.enable = true;
          services.xserver.displayManager.gdm.enable = true;
          programs.hyprland.enable = true;
          programs.hyprland.package = inputs.hyprland.packages.${nixpkgs.system}.hyprland;

          # Cấu hình user
          users.users.mata = {
            isNormalUser = true;
            extraGroups = [ "wheel" "networkmanager" ];  # Quyền sudo và mạng
            #initialPassword = "changeme";  # Đổi mật khẩu sau khi đăng nhập
          };

          # Cấu hình omarchy
          omarchy = {
            full_name = "matacat";
            email_address = "bllackcat142@gmail.com";
            theme = "tokyo-night";  # Hoặc "generated_dark", "generated_light"
            
          };

          # Cấu hình Home Manager
          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            users.mata = {
              imports = [ self.homeManagerModules.default ];
              home.stateVersion = "23.11";  # Phù hợp với nixos-unstable
            };
          };
        }
      ];
    };
  };
}