# 使用

## shaders

- 本地/自定义 shader：`ghostty/shaders/`
- 社区 shader 合集：[KroneCorylus/ghostty-shader-playground](https://github.com/KroneCorylus/ghostty-shader-playground)

社区合集以 git submodule 的形式放在 `ghostty/ghostty-shader-playground`，实际 shader 文件位于子模块的 `public/shaders/` 目录。

### 初始化 / 更新

```bash
# 克隆本仓库后初始化全部子模块(./install 也会自动执行)
git submodule update --init --recursive

# 将合集更新到上游最新版本
git submodule update --remote ghostty/ghostty-shader-playground
```

### 在 Ghostty 中使用

在 `ghostty/config` 中启用，例如：

```ini
custom-shader = "~/.config/ghostty/ghostty-shader-playground/public/shaders/cursor_smear.glsl"
```

> `~/.config/ghostty` 通过 dotbot 链接到本仓库的 `ghostty/` 目录，因此子模块中的 shader 无需额外复制。
