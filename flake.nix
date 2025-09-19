{
  inputs = {
    std.url = "github:divnix/std";
    nixpkgs.url = "github:nixos/nixpkgs";
  };
  outputs = {
    std,
    self,
    nixpkgs,
    ...
  } @ inputs:
    with std;
      growOn {
        inherit inputs;
        cellsFrom = ./main;
        systems = ["x86_64-linux"];
        cellBlocks = with std.blockTypes; [
          (runnables "runners")
        ];
      }
      {
      }
      // {
        formatter.x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.alejandra;
       wezterm = (std.harvest self ["wezterm" "runners"]).x86_64-linux;      };
}
