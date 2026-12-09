## NixOS Configuration

A personal, flake-based NixOS configuration for multiple machines, built around modularity, declarative system management, and a consistent user environment.

This repository brings together system-level configuration, host-specific settings, desktop components, user environments, shell tools, and various utilities. Rather than maintaining separate, unrelated configurations for each machine, it provides a shared set of modules that can be composed into different system profiles.

### Screenshots
<img width="1920" height="1080" alt="изображение" src="https://github.com/user-attachments/assets/11f0a160-62e8-4652-b4d1-e7d1b3f9cb33" />
<img width="1920" height="1080" alt="изображение" src="https://github.com/user-attachments/assets/33976751-3fa3-4d2c-baa9-6e5d567c12bd" />

### modules
- desktop: Graphical environment configuration
- nixos: Common system-level configuration shared across NixOS hosts
- scripts: Small utility scripts and commands for recurring tasks and system management
- shell: shell configuration
- users: User configuration / home-manager
- wrappers: Package wrappers and customizations for existing packages

### How to use SOPS

#### Edit/Add secrets
```bash
nix shell nixpkgs#sops
sops secrets/<secret>.yaml
```

#### Key settings
> sops settings in .sops.yaml
```bash
lla
cat .sops.yaml
```

> generate new key
```bash
nix shell nixpkgs#ssh-to-age
ssh-to-age -i /etc/ssh/ssh_host_ed25519_key.pub
```

> update key settings
```bash
nix shell nixpkgs#sops
sops updatekeys secrets/users.yaml
```
