{
  description = "NixOS-Konfiguration für nixos1 (svbalingen.de)";

  inputs = {
    # Gleicher Stand wie der bisherige Channel nixos-26.05-small.
    # Bewusst vom Channel-Server statt github:NixOS/nixpkgs: Auf dem Server scheitern
    # Nix-Downloads von GitHub-Archiven (Zertifikatsfehler), channels.nixos.org geht.
    # Aktualisieren: nix flake update  (oder automatisch über system.autoUpgrade)
    nixpkgs.url = "https://channels.nixos.org/nixos-26.05-small/nixexprs.tar.xz";
  };

  outputs =
    { self, nixpkgs, ... }:
    {
      # Bauen/aktivieren auf dem Server (im Repo-Verzeichnis):
      #   nixos-rebuild switch --flake .#nixos1 --sudo
      # Plattform (aarch64-linux) kommt aus hardware-configuration.nix.
      nixosConfigurations.nixos1 = nixpkgs.lib.nixosSystem {
        modules = [
          ./configuration.nix
          {
            # Git-Commit der Konfiguration, sichtbar in: nixos-version --configuration-revision
            system.configurationRevision = self.rev or self.dirtyRev or null;
          }
        ];
      };
    };
}
