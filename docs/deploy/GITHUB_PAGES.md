# GitHub Pages 临时发布说明

在备案完成前，App Store Connect 可以先使用 GitHub Pages 作为隐私政策、支持页和营销页的临时公开地址。

## 目标地址

- 隐私政策 URL: `https://ketsu-shan.github.io/PetaffinityApp/privacy/`
- 支持 URL: `https://ketsu-shan.github.io/PetaffinityApp/support/`
- 营销 URL: `https://ketsu-shan.github.io/PetaffinityApp/`
- 宠昵介绍页: `https://ketsu-shan.github.io/PetaffinityApp/petaffinity/`

## GitHub 设置

进入仓库：

`ketsu-shan/PetaffinityApp`

然后打开：

`Settings` -> `Pages`

建议选择：

- Source: `Deploy from a branch`
- Branch: `main`
- Folder: `/docs`

保存后等待 GitHub Pages 部署完成。

## 提交文件

确保仓库根目录包含 `docs/` 文件夹，并且 `docs/` 里至少有：

```text
index.html
styles.css
.nojekyll
privacy/index.html
support/index.html
petaffinity/index.html
robots.txt
sitemap.xml
```

## 备案完成后

备案完成并启用 `tahiti-studio.cn` 后，可以把 App Store Connect 里的 URL 切换成：

- `https://tahiti-studio.cn/privacy/`
- `https://tahiti-studio.cn/support/`
- `https://tahiti-studio.cn/petaffinity/`
