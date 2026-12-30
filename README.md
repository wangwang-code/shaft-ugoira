# Shaft Ugoira

Pixiv-Shaft 的 Rust GIF89a 编码内核。AAR 含 `arm64-v8a` 和 `x86_64` 的
`libshaft_ugoira.so`，最低 Android API 24。JNI 接口由 Pixiv-Shaft 的
`ceui.pixiv.ui.bulk.NativeUgoiraGifEncoder` 提供。

[Build AAR](https://github.com/wangwang-code/shaft-ugoira/actions/workflows/aar.yml)
在 GitHub 托管的 runner 上运行测试、交叉编译、检查 JNI 导出和 16 KB ELF 对齐，
并上传 AAR 和 SHA-256。版本标签与 `Cargo.toml` 一致。5 MiB 以内的 AAR 可直接
纳入 App 的 `app/libs`，超过 5 MiB 的标签构建会将 AAR 和校验文件发布到该版本的 Release。

源码由 SoxiaLiSA 为 Pixiv-Shaft 实现，来自
[上游提交](https://github.com/CeuiLiSA/Pixiv-Shaft/commit/84285c529632eb26993ae6f2ce74d445376eb38a)。
本仓库沿用 [GPL-2.0-only](LICENSE)。
