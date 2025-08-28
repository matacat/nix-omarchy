# Hướng dẫn cài đặt NixOS với Omarchy

## Sau khi đã mount và tạo cấu hình cơ bản:

### Bước 1: Clone repository
```bash
nix-shell -p git
git clone https://github.com/matacat/nix-omarchy.git /tmp/nix-omarchy
```

### Bước 2: Backup và copy cấu hình
```bash
# Backup hardware-configuration.nix gốc
sudo cp /mnt/etc/nixos/hardware-configuration.nix /tmp/hardware-configuration.nix.backup

# Copy cấu hình từ repo
sudo cp -r /tmp/nix-omarchy/* /mnt/etc/nixos/

# Khôi phục hardware-configuration.nix gốc (QUAN TRỌNG!)
sudo cp /tmp/hardware-configuration.nix.backup /mnt/etc/nixos/hardware-configuration.nix
```

### Bước 3: Cài đặt
```bash
# Cài với flake (cấu hình đầy đủ với Hyprland)
sudo nixos-install --flake /mnt/etc/nixos#nixos

# HOẶC cài với configuration.nix đơn giản (GNOME)
sudo nixos-install
```

### Bước 4: Sau khi reboot
```bash
# Đặt mật khẩu cho user mata
sudo passwd mata

# Tạo swapfile
sudo dd if=/dev/zero of=/swapfile bs=1M count=8192 status=progress
sudo chmod 600 /swapfile
sudo mkswap /swapfile
sudo swapon /swapfile
echo "/swapfile none swap sw 0 0" | sudo tee -a /etc/fstab
```

## Cấu hình có sẵn:

### Với Flake (flake.nix):
- **Hostname**: nixos
- **User**: mata  
- **DE**: Hyprland + GDM
- **Theme**: Tokyo Night
- **Email**: bllackcat142@gmail.com

### Với Configuration đơn giản (configuration.nix):
- **Hostname**: nixos
- **User**: mata
- **DE**: GNOME + GDM
- **Packages**: firefox, git, vim, nano, htop, neofetch

## Lưu ý:
- Luôn giữ file `hardware-configuration.nix` gốc
- User `mata` có quyền sudo (wheel group)
- SSH được enable
- Flakes được enable sẵn
