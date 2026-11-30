# tern-cn

[Tern](https://stencil.so/tern) 终端的深度简体中文汉化插件。

- **插件版本**：`v0.4.0`
- **当前适配 Tern 版本**：**`0.9.39`**（build `9ca0ebf`，支持 Windows / macOS 双平台自动识别，已通过全量 244 条命令与 14 个原生设置页实测验证）
- **向上兼容策略**：`window.luau`（命令映射）与 `zh-cn.css`（核心语义样式）跨版本稳定；原生设置页深度汉化独立拆分于 `prefs-zh-cn.css`，在搜索设置或版本迭代时自动保护不串味。

> 本项目基于 [maicent/tern-zh-cn](https://github.com/maicent/tern-zh-cn) 进行深度扩展与重构，衷心感谢原作者 [@maicent](https://github.com/maicent) 的开创性思路与基础实现！

---

## 效果预览

| 原生设置页（浅色模式） | 原生设置页（深色模式） |
| :---: | :---: |
| ![原生设置页浅色](docs/preview-settings-light.png) | ![原生设置页深色](docs/preview-settings-dark.png) |

| 界面风格选择器 | 小组件编辑器 |
| :---: | :---: |
| ![界面风格选择器](docs/preview-interface-style.png) | ![小组件编辑器](docs/preview-widgets.png) |

---

## 核心特性

### 1. 全量 244 条内置命令中文映射（`window.luau`）
- 覆盖 Tern `0.9.39` 全部 **244** 条内置命令（同时向后兼容 `0.9.36` 全部 245 条命令），按 15 个中文使用场景归类；在命令面板（`Ctrl+Shift+P` / `⌘K`）中直接输入中文关键词即可快速搜索并执行，并按运行平台自动切换「文件资源管理器 / 访达」等本地化文案。
- **向上兼容设计**：窗口启动时动态读取 `cx.actions:list()` 与 `cx.actions:describe()`，根据当前块上下文自动控制可用状态；若未来版本移除某条命令会自动静默跳过，若改动命令 ID 但保留英文标题则自动按英文标题回退执行。

### 2. 原生设置页 14 大分类深度汉化（`prefs-zh-cn.css`）
- 直接汉化 Tern 原生设置面板（`⌘,`），不额外增加侵入式面板或冗余菜单：
  - 左侧导航栏 2 大分组（应用 / 系统）与全部 **14 个设置分类**：常规、智能体、外观、终端、命令透镜、数据库、笔记本、Carly 助手、快捷键、Git、插件、会话、远程主机、高级。
  - 覆盖 **98 个分组标题、354 个设置项标题与中文说明、140+ 个分段开关选项**及常用操作按钮，支持 Windows / macOS 双平台自动分流，完整保留 Tern 原生分段滑动动效与浅色/深色主题自适应，并自动修复 `0.9.39` 新增的 `60ch` 换行约束与隐藏重复英文分区脚注（`.pf-fn`）。
- **防串味与搜索保护**：
  - 14 个设置页均采用页面内容特征 `:has(...)` 语义锚定，避免导航调整导致跨页错位；
  - 全部页面规则附带 `:not(:has(.pf-found))`，在设置页顶部搜索栏输入关键词时自动退回原词，绝不错位；
  - 版本号、主题名、快捷键 action ID、会话计数等动态信息刻意保留原样不误覆盖。

### 3. 核心界面、弹窗、小组件与块汉化（`zh-cn.css`）
- **命令面板（`⌘K`）**：全部 9 个作用域页签（基于 `[title^="..."]` 语义锚定，不再受排序变动影响）及底栏按键提示；
- **界面风格选择器**：布局 / 材质 / 密度 13 项及底栏 `预览 / 应用 / 还原`（搜索过滤时自动退回防错位）；
- **小组件编辑器**：标题、拖拽说明、4 种底栏样式切换、4 大分组及全部 16 个小组件卡片与预览胶囊；
- **常用界面与弹窗**：标签栏默认会话名与 Rail 侧栏按钮标签、待关注通知中心（`⇧⌘I`）、滚动查找无匹配提示、添加远程主机弹窗（`⌃⌘N`）、任务管理器块（Procs：`列表 / 树形`、`进程名`、`内存`）。

---

## 安装与更新

### 方式一：命令行一键安装（推荐）

```sh
tern plugin install github.com/NoFires/tern-cn
```

更新或覆盖已安装的旧版汉化插件（包含原版 `zh-cn`）：

```sh
tern plugin install github.com/NoFires/tern-cn --force
```

### 方式二：在 Tern 设置中安装

打开 Tern 设置（`⌘,`）→ **Plugins（插件）** → **Install…（安装插件…）**，填入：

```text
github.com/NoFires/tern-cn
```

安装完成后点击 **Reload（重新加载）** 即可生效。

### 方式三：本地克隆安装

```sh
git clone https://github.com/NoFires/tern-cn.git
tern plugin install ./tern-cn --force
```

---

## 版本适配说明

| 插件版本 | 适配 Tern 版本 | 验证范围 |
| :--- | :--- | :--- |
| `v0.4.0` | **`0.9.39` (`9ca0ebf`)** | Windows & macOS 双平台适配；修复 `0.9.39` 新增 `max-width: 60ch` 导致的说明竖排换行问题并隐藏重复 `.pf-fn` 英文脚注；适配常规页合并 `Shell` + 新增 `新块摆放位置`、外观页 `Theme`/`Text` 重组 + 新增 `响铃涟漪特效`/`CRT 关机动画` 与 `空对话欢迎动画` 3 项调整 |
| `v0.3.1` | `0.9.36` (`7123a24`) | Windows & macOS 双平台适配；全量 245/245 内置命令（含 `edit_draft`）、14 个原生设置页防错位自动分流、渲染器 4 选项、Rail 侧栏与 Procs 表头补全 |
| `v0.3.0` | `0.9.35` (`ccfae03`) | 全量 244/244 内置命令、14 个原生设置页（99 分组 / 353 项 / 144 分段按钮）、命令面板、风格选择器、小组件编辑器、远程主机弹窗、通知中心、任务管理器 |

> 如你的 Tern 版本高于 `0.9.39` 且发现个别原生设置项文字错位，可先在 `plugin.toml` 的 `styles` 中暂时移除 `prefs-zh-cn.css`（回退为纯语义稳定模式），并欢迎提交 Issue 反馈新版本差异。

## 文件结构与向上兼容维护

```text
tern-cn/
├── plugin.toml        # 插件清单（schema = 1, id = "zh-cn"）
├── window.luau        # 245 条内置命令动态发现与中文映射
├── zh-cn.css          # 语义化核心界面/弹窗/小组件样式（跨版本稳定）
├── prefs-zh-cn.css    # 原生设置页 14 大分类深度汉化样式（可独立开关）
├── docs/              # README 预览截图
└── LICENSE            # MIT 开源协议
```

- **双样式表解耦**：核心语义样式（`zh-cn.css`）与原生设置页样式（`prefs-zh-cn.css`）相互独立。如果未来 Tern 某次大版本更新调整了设置项顺序，只需更新 `prefs-zh-cn.css`，或在 `plugin.toml` 的 `styles` 中临时移除 `prefs-zh-cn.css` 即可立即降级为纯语义稳定模式。

## 已知边界（受限于 Tern 当前插件 API）

- Tern 目前尚未提供官方 i18n 字符串表接口，因此以下区域保持英文原文：
  - 系统原生顶部菜单栏（macOS Menu Bar）与右键原生菜单；
  - 鼠标悬停提示（HTML `title` Tooltip）与输入框占位文字（`placeholder`）；
  - 命令面板中内置英文命令原行（中文包装项与英文原行并存，直接输入中文搜索即可）；
  - 运行时动态生成的通知文案与部分按需加载块内动态文本。

---

## 致谢

- 感谢 [@maicent](https://github.com/maicent) 创建的 [maicent/tern-zh-cn](https://github.com/maicent/tern-zh-cn)，本项目在其插件结构与汉化思路之上完成深度扩展。
- 感谢 [Stencil](https://stencil.so/tern) 团队打造了优秀的 Rust 原生终端 Tern 及灵活的 Luau + CSS 插件机制。

## 许可证

本项目采用 [MIT License](LICENSE) 开源。
