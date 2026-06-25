# Image Toolkit — Claude Code Plugin

图像处理插件，提供裁剪 (crop)、旋转 (rotate)、灰度转换 (grayscale) 三个核心功能。

## 前置依赖

```bash
pip3 install Pillow
```

## 本地测试

```bash
claude --plugin-dir ./image-toolkit
```

启动后可用的 skill 命令：

```
/image-toolkit:crop ./photo.jpg 100 100 500 400
/image-toolkit:rotate ./photo.jpg 90 --expand
/image-toolkit:grayscale ./photo.jpg --mode dither
```

## 插件结构

```
image-toolkit/
├── .claude-plugin/
│   └── plugin.json           # 插件元数据清单
├── skills/
│   ├── crop/
│   │   └── SKILL.md          # 裁剪技能
│   ├── rotate/
│   │   └── SKILL.md          # 旋转技能
│   └── grayscale/
│       └── SKILL.md          # 灰度转换技能
├── agents/
│   └── image-processor.md    # 批量/链式图像处理 agent
├── hooks/
│   └── hooks.json            # 写入后自动验证图像完整性
├── scripts/
│   └── validate-image.sh     # 图像验证脚本
├── LICENSE
└── README.md
```

