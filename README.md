# Ser2Net Windows Distribution

This repository contains the Windows distribution layer for Ser2Net:

- Windows Service wrapper (`Ser2Net.Service`)
- Windows tray/manager UI (`Ser2Net.Tray`)
- Windows package configuration and default mappings
- Inno Setup installer
- GitHub Actions workflow for framework-dependent and self-contained packages

The upstream Ser2Net C source is kept as a Git submodule at `external/ser2net`, sourced from `https://github.com/cminyard/ser2net.git`.

## Repository Layout

```text
external/ser2net/        Upstream ser2net source submodule
windows/                 .NET Windows service, tray, and shared core projects
config/windows.yml        Windows default ser2net configuration
installer/ser2net.iss     Inno Setup installer definition
scripts/                  Windows package build helpers
docs/                     Windows packaging, signing, and planning docs
```

## Clone

```sh
git clone --recurse-submodules <repo-url>
```

For an existing clone:

```sh
git submodule update --init --recursive
```


## Updating Upstream Ser2Net

The submodule is configured to track upstream `master`, but builds use the pinned gitlink commit recorded by this repository. To update the native Ser2Net source intentionally:

```sh
git submodule update --remote external/ser2net
git add external/ser2net .gitmodules
git commit -m "Update upstream Ser2Net submodule"
```
## Build Model

The CI workflow builds native `ser2net.exe` from `external/ser2net`, stages it into `dist/Ser2Net`, then publishes the .NET Windows service and tray tools in two variants:

- framework-dependent: does not bundle the .NET runtime
- self-contained: bundles the .NET runtime

Both variants are packaged as Inno Setup installers and portable zip files.

