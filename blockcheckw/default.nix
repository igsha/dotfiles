{ lib, rustPlatform, fetchFromGitHub, zapret2 }:

# nix shell .#nixosConfigurations.ginnungagap.pkgs.blockcheckw
rustPlatform.buildRustPackage rec {
  pname = "blockcheckw";
  version = "0.12.1";

  src = fetchFromGitHub {
    owner = "rcd27";
    repo = pname;
    rev = "v${version}";
    hash = "sha256-+h/DWeo8zTgsXS+2Maab1J/yK70Vk+kzuQY5HqDkaVk=";
  };

  cargoHash = "sha256-q86Sg2rgbo9Q1RkY6SeNJvX5oaVwVXLcBjK4UVqq0Xc=";

  doCheck = false;
  postPatch = ''
    substituteInPlace src/config.rs \
      --replace-fail 'nfqws2_path: nfqws2_path("/opt/zapret2"),' 'nfqws2_path: "${zapret2}/bin/nfqws2".to_string(),' \
      --replace-fail 'zapret_base: "/opt/zapret2".to_string(),' 'zapret_base: "${zapret2}/share/zapret2".to_string(),'
  '';

  meta = {
    description = "blockcheck2.sh wrapper for better scanning speed";
    homepage = "https://github.com/rcd27/blockcheckw";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ igsha ];
    mainProgram = pname;
  };
}
