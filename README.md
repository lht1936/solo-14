# 免费音乐播放器

一个基于 SwiftUI 开发的 macOS 应用，可以从抖音和 B 站搜索免费音乐，提取音频并播放。

## 功能特性

- 🔍 **音乐搜索**：支持从抖音和 B 站搜索音乐
- 🎵 **音频提取**：自动从视频中提取音频
- 🎧 **音乐播放**：内置完整的音频播放器，支持播放/暂停、进度拖动、音量调节
- 📝 **历史记录**：自动保存播放历史，支持查看和清空
- 🎨 **现代化界面**：采用 SwiftUI 开发的原生 macOS 界面

## 系统要求

- macOS 13.0 或更高版本
- Xcode 14.0 或更高版本

## 项目结构

```
FreeMusicPlayer/
├── Models/
│   ├── MusicItem.swift          # 音乐数据模型
│   └── HistoryItem.swift        # 历史记录模型
├── ViewModels/
│   ├── MusicSearchViewModel.swift  # 搜索视图模型
│   └── MusicPlayerViewModel.swift  # 播放器视图模型
├── Services/
│   ├── SearchService.swift      # 搜索服务
│   ├── AudioExtractor.swift     # 音频提取服务
│   └── HistoryManager.swift     # 历史记录管理
└── Views/
    └── ContentView.swift        # 主界面
```

## 使用说明

1. 用 Xcode 打开 `FreeMusicPlayer.xcodeproj`
2. 选择目标设备为 Mac
3. 点击运行按钮

### 搜索音乐

1. 在搜索框输入歌名
2. 选择搜索平台（抖音/B站）
3. 点击搜索按钮或按回车键
4. 在搜索结果中点击播放按钮开始播放

### 播放控制

- 播放/暂停按钮控制播放状态
- 拖动进度条跳转到指定位置
- 调节音量滑块控制音量
- 点击停止按钮停止播放

### 查看历史

1. 切换到"历史"标签页
2. 查看所有播放过的音乐
3. 点击历史记录中的项目可以重新播放
4. 点击"清空历史"清除所有记录

## 注意事项

- 当前版本使用模拟数据演示功能
- 实际使用时需要集成真实的抖音和 B 站 API
- 音频提取功能需要集成 FFmpeg 或其他音频处理库
- 项目仅用于学习和研究目的

## 许可证

MIT License
