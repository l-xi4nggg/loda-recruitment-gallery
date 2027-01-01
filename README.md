# LODA 招商图库

在线网址：https://l-xi4nggg.github.io/loda-recruitment-gallery/

- 外省招商 45 张，同城招商 357 张，共 402 张。
- 两个大类内按源文件夹分小类，也可按省份查看全部风格。
- 搜索、大图预览、原图下载、链接分享、高棉语/中文/英文（默认高棉语）、深浅模式。
- 排除 PSD、Excel、Style Preview 和预览拼版。原始来源文件不作修改。

GitHub Pages 发布 `publish-site/`，缩略图用于快速浏览；原图保存在仓库 `assets/`，通过 GitHub 原图地址访问。GitHub Actions 自动部署。

## 本地更新

使用 PowerShell 7 运行 `./import.ps1` 扫描两个来源目录，随后运行 `node check-gallery.cjs` 和 `node prepare-github.cjs`。原图保留原始 PNG/JPG 格式。

仅更新同城时运行 `./import.ps1 -LocalOnly` 和 `node prepare-github.cjs local`。同城文件按 SHA256 校验；修改后的原图及缩略图使用内容版本标识刷新缓存，保留原有分享 ID。外省招商数据保持原样。

来源：

- E:/ChatGPT(Work)/图片素材/Facebook/Exp/外省招商
- D:/LODA/PSD File/Be Agency/招商/同城招商图

2026-12-13：GitHub Pages 部署成功，构建与发布步骤全部通过。分类隔离、省份全风格展示、图片路径和 PSD 排除检查通过。

外省招商更新：使用 PowerShell 7 运行 ./import.ps1 -InternationalOnly，来源为上述 E 盘目录。同城招商继续保留当前导入数据。

旧版外省招商 2,425 张已从当前图库及发布原图中删除。retired-provincial-folders.json 记录停用文件夹，防止后续扫描重新导入。源素材盘未修改。

当前外省正式版本：A01-橙蓝门店-20261231（45张、22省）。已替换此前两组96张，测试稿不导入，源目录保留。
