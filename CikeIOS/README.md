# 此刻 iOS

这是“此刻”的原生 iOS 版本，使用 SwiftUI 开发。

## 功能

- 首页文字入口
- 全屏发布页
- 支持文字、图片、图文混合发布
- 我的页面头像、昵称、相册汇总、发布流
- 删除发布
- 数据保存在 iPhone 本地 App 沙盒，不上传服务器

## 运行到 iPhone

1. 在 Mac 上安装完整 Xcode。
2. 打开 `Cike.xcodeproj`。
3. 左上角选择真机 iPhone。
4. 在项目 Signing & Capabilities 里登录 Apple ID，并选择 Team。
5. 点运行按钮。

普通 Apple ID 可以装到自己的手机上测试，但签名有效期通常较短。想长期稳定使用或通过 TestFlight 安装，需要 Apple Developer 账号。
