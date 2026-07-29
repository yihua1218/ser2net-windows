# GitHub Actions Windows Package

This repository includes `.github/workflows/windows-package.yml` to build and publish Windows packages in CI.

## What It Builds

- MSYS2/UCRT64 build of `gensio`
- MSYS2/UCRT64 build of `ser2net.exe`
- Framework-dependent portable folder at `dist/Ser2Net-framework`
- Self-contained portable folder at `dist/Ser2Net-runtime`
- Framework-dependent Inno Setup installer at `dist/installer/Ser2Net-<version>-win64.exe`
- Self-contained Inno Setup installer at `dist/installer/Ser2Net-<version>-win64-runtime.exe`
- Framework-dependent portable zip at `dist/installer/Ser2Net-<version>-win64-portable.zip`
- Self-contained portable zip at `dist/installer/Ser2Net-<version>-win64-runtime-portable.zip`
- SHA-256 checksum list at `dist/installer/Ser2Net-<version>-win64-SHA256SUMS.txt`

## When It Runs

- Push to `main` or `master`
- Pull request
- Manual `workflow_dispatch` for either an artifact-only build or a GitHub Release
- Tags matching `v*`

## Artifacts

Every successful run uploads a GitHub Actions artifact named:

```text
Ser2Net-<version>-win64
```

The artifact contains:

- `Ser2Net-<version>-win64.exe`
- `Ser2Net-<version>-win64-runtime.exe`
- `Ser2Net-<version>-win64-portable.zip`
- `Ser2Net-<version>-win64-runtime-portable.zip`
- `Ser2Net-<version>-win64-SHA256SUMS.txt`
- `dll-inventory.txt`

## Release Publishing

The workflow publishes a release only after every package validation and checksum step succeeds. The release tag must exactly match the upstream package version in `external/ser2net/configure.ac` using this format:

```text
v<version>-win64
```

For example, Ser2Net `4.6.7` must use `v4.6.7-win64`. A mismatched tag fails before publishing, preventing a release whose tag and binary metadata disagree.

If the release tag already exists, it must point to the commit being built. The workflow refuses to replace assets on a same-named release from a different commit.

### Publish from the Actions page

1. Open **Actions** and select **Windows Package**.
2. Choose **Run workflow** and select the commit or branch to release.
3. Set `publish_release` to `true`.
4. Enter the exact `release_tag`, such as `v4.6.7-win64`.
5. Run the workflow.

GitHub Actions creates the tag at the selected commit, creates the release with generated notes, and uploads both installers, both portable zip files, and the SHA-256 checksum list.

Leave `publish_release` set to `false` when you only want a build artifact.

### Publish by pushing a tag

Pushing the correctly formatted tag remains supported:

```sh
git tag v4.6.7-win64
git push origin v4.6.7-win64
```

Do not create the tag until the same commit has passed a normal `main` or manual artifact-only build.

## Gensio Source

The workflow builds `gensio` from `https://github.com/cminyard/gensio.git`.

By default it uses the gensio commit that was validated during local Windows packaging:

```yaml
GENSIO_REF: 0a00359305f211dbe844ec7eaa6962c7f1af52b1
```

Change this value in `.github/workflows/windows-package.yml` to pin a specific gensio tag or commit.

## Code Signing Preparation

The SignPath Foundation application preparation is tracked in:

- `docs/signpath-foundation-application.md`
- `docs/code-signing-policy.md`
- `docs/privacy.md`

After SignPath approval, the workflow should sign Ser2Net project binaries before packaging and sign the final Inno Setup installers before upload. Upstream DLLs may be included unsigned, but should not be signed as Ser2Net project binaries unless they are built and maintained by this repository.
