# GitHub Actions Windows Package

這個 repository 已加入 `.github/workflows/windows-package.yml`，用來在 CI 裡編譯並發佈 Windows package。

## 產出內容

- MSYS2/UCRT64 編譯的 `gensio`
- MSYS2/UCRT64 編譯的 `ser2net.exe`
- `dist/Ser2Net-framework` framework-dependent portable folder
- `dist/Ser2Net-runtime` self-contained portable folder
- `dist/installer/Ser2Net-<version>-win64.exe` framework-dependent Inno Setup 安裝程式
- `dist/installer/Ser2Net-<version>-win64-runtime.exe` self-contained Inno Setup 安裝程式
- `dist/installer/Ser2Net-<version>-win64-portable.zip` framework-dependent portable zip
- `dist/installer/Ser2Net-<version>-win64-runtime-portable.zip` self-contained portable zip
- `dist/installer/Ser2Net-<version>-win64-SHA256SUMS.txt` SHA-256 checksum 清單

## 觸發條件

- Push 到 `main` 或 `master`
- Pull request
- 手動執行 `workflow_dispatch`，可選擇只建 artifact 或建立 GitHub Release
- 符合 `v*` 的 tag

## Artifacts

每次成功執行都會上傳一個 GitHub Actions artifact：

```text
Ser2Net-<version>-win64
```

artifact 內容包含：

- `Ser2Net-<version>-win64.exe`
- `Ser2Net-<version>-win64-runtime.exe`
- `Ser2Net-<version>-win64-portable.zip`
- `Ser2Net-<version>-win64-runtime-portable.zip`
- `Ser2Net-<version>-win64-SHA256SUMS.txt`
- `dll-inventory.txt`

## Release 發佈

workflow 只會在所有 package 驗證與 checksum 步驟都成功後發佈 release。Release tag 必須與 `external/ser2net/configure.ac` 內的 upstream package 版本完全一致，格式如下：

```text
v<version>-win64
```

例如 Ser2Net `4.6.7` 必須使用 `v4.6.7-win64`。如果 tag 與 binary version metadata 不一致，workflow 會在發佈前失敗，避免建立版本標示錯誤的 release。

如果 release tag 已存在，它必須指向這次 build 的 commit。workflow 不會用另一個 commit 的產物覆蓋同名 release assets。

### 從 Actions 頁面發佈

1. 開啟 **Actions**，選取 **Windows Package**。
2. 選擇 **Run workflow**，並選取要發佈的 commit 或 branch。
3. 將 `publish_release` 設為 `true`。
4. 輸入正確的 `release_tag`，例如 `v4.6.7-win64`。
5. 執行 workflow。

GitHub Actions 會在所選 commit 建立 tag、建立包含自動產生 release notes 的 release，並上傳兩個 installers、兩個 portable zip files 與 SHA-256 checksum 清單。

如果只需要 build artifact，請將 `publish_release` 保持為 `false`。

### 透過 push tag 發佈

仍可透過 push 格式正確的 tag 發佈：

```sh
git tag v4.6.7-win64
git push origin v4.6.7-win64
```

建立 tag 前，應先確認相同 commit 已通過一般 `main` build 或手動 artifact-only build。

## Gensio 來源

workflow 會從 `https://github.com/cminyard/gensio.git` 編譯 `gensio`。

預設使用本機 Windows package 驗證過的 gensio commit：

```yaml
GENSIO_REF: 0a00359305f211dbe844ec7eaa6962c7f1af52b1
```

如果要固定 gensio 版本，可以在 `.github/workflows/windows-package.yml` 把這個值改成特定 tag 或 commit。

## Code Signing 準備

SignPath Foundation 申請準備資料整理在：

- `docs/signpath-foundation-application.zh-TW.md`
- `docs/code-signing-policy.zh-TW.md`
- `docs/privacy.zh-TW.md`

SignPath 通過後，workflow 應先簽 Ser2Net project binaries，再打包 installers 與 portable zips；最終 Inno Setup installers 也要在 upload 前簽章。upstream DLLs 可以 unsigned 形式包含在 package 裡，但除非它們是在此 repository 中 build 且由本專案維護，否則不要當成 Ser2Net project binaries 簽章。
