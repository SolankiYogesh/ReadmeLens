# ReadmeLens

轻巧快捷的 macOS 原生 Markdown 阅读器，专为阅读 README 而设计。

## 关于 ReadmeLens

打开 `.md` 文件，即可按 GitHub 的样式阅读，无需浏览器或本地开发服务器。**应用以只读方式打开文档**，不会修改你的文件。

> [!NOTE]
> 这是内置欢迎页。按 ⌘O 打开自己的文件。

> [!TIP]
> 点击工具栏中的彩色圆点即可切换主题。应用内置九款主题，圆点始终显示当前主题的强调色。

## README 中的 HTML

实际使用中，五分之四的 README 包含原始 HTML，例如居中的标志、成排的徽章、`<details>` 折叠区块和 `<kbd>` 按键标记。ReadmeLens 支持渲染其中一部分安全的标签。

<div align="center">

**这个区块通过 `<div align="center">` 居中显示。**

</div>

行内标签也能显示。按 <kbd>⌘O</kbd> 打开文件，H<sub>2</sub>O 演示下标，<b>粗体</b>和<i>斜体</i>由标签实现。

<details>
<summary>可折叠区块</summary>

`<details>` 会显示为带展开三角形的区块，方便浏览较长的 README。再次点击上方标题即可收起。

</details>

此处的 HTML 不会执行。`<script>`、`<style>` 和 `<iframe>` 会被丢弃。

## 浏览文档

其他文件的链接会在当前窗口打开。按 <kbd>⌘[</kbd> 后退，按 <kbd>⌘]</kbd> 前进，也可以使用工具栏上的箭头。指向当前文档标题的链接会滚动到对应位置。

在访达中选中多个文件并打开、将文件拖到窗口中，或按 <kbd>⌘O</kbd> 选择多个文件。工具栏的箭头可在这些文档之间切换，旁边会显示当前浏览进度。

本地图片按文档所在文件夹解析。由于应用的沙盒限制，首次打开需要读取同一文件夹中其他内容的文档时，应用会提示授予该文件夹的读取权限。

## 实时预览

把此窗口放在编辑器旁边。保存文件后，ReadmeLens 会刷新内容并保留阅读位置，短暂显示**已更新**提示。

即使编辑器通过写入临时文件并替换原文件的方式保存，自动刷新也能正常工作。按 <kbd>⇧⌘R</kbd> 可切换此功能。

## 大纲与查找

较长的 README 会在左侧显示**大纲**。点击标题可跳转，滚动时会标出正在阅读的章节。按 <kbd>⌥⌘S</kbd> 可切换大纲。

按 <kbd>⌘F</kbd> 在文档中查找。正文和代码块中的匹配项都会高亮，当前匹配项会更醒目。按 <kbd>⌘G</kbd> 查找下一个，按 <kbd>⇧⌘G</kbd> 查找上一个。

## 快速查看

在访达中选择任意 `.md` 文件，再按 <kbd>空格键</kbd>，即可在快速查看中预览。应用自带快速查看扩展，扩展与主应用共用解析器、主题和渲染组件。

扩展在独立的沙盒中运行，无法读取主应用的设置，因此其外观跟随系统。

## 个性化设置

按 <kbd>⌘,</kbd> 打开设置，可选择主题、调整正文和代码字号及正文栏宽度，也可开启阅读模式来缩窄正文栏。

按 <kbd>⌘+</kbd> 放大，按 <kbd>⌘−</kbd> 缩小，按 <kbd>⌘0</kbd> 恢复实际大小。

在**设置 ▸ 主题**中找到主题文件夹。将 `.json` 主题文件放入其中，主题就会出现在选择列表里。点击**将当前主题导出为 JSON**可获得一份完整的主题文件，便于继续编辑。加载失败时，应用会列出文件名、字段及其值。

按 <kbd>⌘P</kbd> 或点击工具栏的打印按钮即可打印。在打印面板中选择 **PDF ▸ 存储为 PDF** 可保存 PDF 文件。文件由系统打印服务写入，应用依然只需读取权限。

## 打开 Markdown 文件

ReadmeLens 首次启动时会询问是否将其设为 Markdown 文件的默认阅读器。之后也可通过**文件 ▸ 用 ReadmeLens 打开 Markdown 文件…**设置。这适用于 `.md` 和 `.markdown` 文件，普通 `.txt` 文件的关联保持原样。

macOS 只允许将已安装的应用设为默认应用。请把 ReadmeLens 放在“应用程序”文件夹中。

## 文本格式

文字可以显示为**粗体**、*斜体*、***粗斜体***、~~删除线~~或 `行内代码`。[这样的链接](https://github.com)会在浏览器中打开。

嵌套样式也会正确显示，例如**粗体中的 _斜体_**。

## 列表

- 无序列表
- 嵌套示例
  - 第一个子项
  - 第二个子项
- 返回顶层

1. 有序列表
2. 自动连续编号
3. 长列表同样适用

### 任务列表

- [x] 将 Markdown 解析为区块
- [x] 主题配色系统
- [x] GitHub Dark 和另外八款主题
- [x] 行内和区块 HTML
- [x] 本地图片、相对链接及锚点
- [x] 语法高亮
- [x] 保存后自动刷新
- [x] 大纲和查找
- [x] 快速查看预览
- [x] 设置窗口和自定义主题
- [x] 打印和 PDF
- [ ] Mermaid 图表

## 表格

| 功能 | 状态 | 阶段 |
|:-----|:----:|-----:|
| 区块解析 | 已完成 | 1 |
| 九款主题 | 已完成 | 2 |
| HTML 渲染 | 已完成 | 3 |
| 链接和本地图片 | 已完成 | 4 |
| 语法高亮 | 已完成 | 5 |
| 自动刷新 | 已完成 | 6 |
| 大纲和查找 | 已完成 | 7 |
| 快速查看 | 已完成 | 8 |
| 设置和自定义主题 | 已完成 | 9 |
| 打印和 PDF | 已完成 | 10 |
| 查找和目录 | 待处理 | 7 |

## 代码

围栏式代码块会显示语言标签，根据当前主题进行语法高亮。将指针移到代码块上即可看到复制按钮。

```swift
/// Resolves a token kind to a colour from the active theme.
func syntaxColor(_ kind: TokenKind) -> Color {
    let fallback = 0xE6EDF3
    return syntax[kind] ?? Color(hex: fallback)
}
```

```python
def summarise(counts: dict[str, int], limit: float = 0.5) -> list[str]:
    # keep only the entries worth reporting
    return [name for name, n in counts.items() if n > limit]
```

```typescript
export async function load(url: string): Promise<Theme[]> {
  const response = await fetch(url);   // network
  if (!response.ok) throw new Error(`failed: ${response.status}`);
  return response.json();
}
```

```bash
# build and run the tests
xcodebuild -project ReadmeLens.xcodeproj -scheme ReadmeLens test
```

```json
{ "theme": "github-dark", "fontSize": 15, "followSystem": false }
```

```sql
SELECT name, count(*) AS uses FROM themes WHERE active = true GROUP BY name;
```

应用可识别约二十种编程语言。无法识别的语言标签会以普通代码文本显示。

## 引用

> 引用块左侧带有竖线，文字颜色更淡。
>
> 引用可以包含多个段落。

## 开发计划

计划中的阶段均已完成。原先暂缓的项目包括 Mermaid 图表和 LaTeX 数学公式。当时抽样的 18 份 README 均未使用 Mermaid。

---

本项目采用 MIT 许可证。主题配色参照 GitHub Primer 和 Dracula 已发布的配色方案，两者也采用 MIT 许可证。
