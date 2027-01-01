@echo off
rem The command encode-arabic for Windows, run from the published image. See INSTALL.md.
rem Uses Docker on Windows if there is any, otherwise Docker inside WSL.
setlocal
set "DOCKER=docker"
where docker >nul 2>nul || set "DOCKER=wsl -u root -e docker"
%DOCKER% run --rm -i --network none ghcr.io/otakar-smrz/encode-arabic encode-arabic %*
