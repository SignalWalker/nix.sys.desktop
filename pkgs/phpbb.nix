{ pkgs, inputs, ... }: let
  majorVersion = "3.3";
  minorVersion = "19";
  version = "${majorVersion}.${minorVersion}";
  in
  pkgs.fetchzip {
    url = "https://download.phpbb.com/pub/release/${majorVersion}/${version}/phpBB-${version}.zip";
    hash = "sha256-qPuyTcYEJ46X9GiOgtPZGjGLmO/AjV2/y8vKtkQ9EWw=";

}
