# 📊 moon_cove_report: MoonBit 覆盖率报告生成工具

[English](https://github.com/PingGuoMiaoMiao/moon_cove_report/blob/main/README.md) |[简体中文](https://github.com/PingGuoMiaoMiao/moon_cove_report/blob/main/README_zh_CN.md)

[![Build Status](https://img.shields.io/github/actions/workflow/status//PingGuoMiaoMiao/moon_cove_report/check.yaml)](https://github.com//PingGuoMiaoMiao/moon_cove_report/actions)
[![License](https://img.shields.io/github/license//PingGuoMiaoMiao/moon_cove_report)](LICENSE)



🚀 **主要特性**

- 📊 ​​覆盖率可视化​​ - 生成详细的 HTML 覆盖率报告

- 📁 ​​多文件支持​​ - 处理大型项目的覆盖率数据

- 🔍 ​​智能路径解析​​ - 自动匹配源文件路径

- 📝 ​​详细报告​​ - 提供文件级和行级覆盖率详情


## 📥 安装
# 克隆项目

```bash
git clone https://github.com/yourusername/coverage-reporter.git
cd coverage-reporter
```

# 安装依赖
```bash
moon update
```

## 🏃 快速开始
- 在被测项目（例如 core）根目录导出 Bisect 文本（推荐官方方式）
```bash
moon coverage report > /absolute/path/to/bisect.coverage
```
- 生成 HTML 报告（位置参数用法）
```bash
moon run main /absolute/path/to/bisect.coverage /absolute/path/to/src /absolute/path/to/reports
```
- 生成 HTML 报告（flags 用法，等价）
```bash
moon run main -c /absolute/path/to/bisect.coverage -s /absolute/path/to/src -o /absolute/path/to/reports
```
- 额外打印某目录聚合覆盖率（例如 core 目录）
```bash
moon run main -c /path/bisect.coverage -s /path/src -o /path/reports -d /path/core
```

## ⚙️ 参数说明
| 参数/选项            | 说明                          | 示例值                    |
|---------------------|-------------------------------|--------------------------|
| coverage_path / -c  | Bisect 覆盖率文件或目录路径    | /abs/path/bisect.coverage |
| source_dir   / -s   | 源代码目录                     | /abs/path/src            |
| output_dir   / -o   | 报告输出目录                   | /abs/path/reports        |
| dir_coverage / -d   | 额外统计的目录（可选）         | /abs/path/core           |
| --verbose / -v      | 打印详细日志（可选）           |                          |

reports/

## 🔍 查看报告
# 报告生成后，打开输出目录中的 index.html文件：

# macOS
```
open reports/index.html
```

# Windows
```
start reports/index.html
```

# Linux
```
xdg-open reports/index.html
```

## 🛠️ 高级用法
- 目录作为覆盖率输入（自动合并其中 .txt/.lcov）
```bash
moon run main -c /abs/path/coverage_dir -s /abs/path/src -o /abs/path/reports
```
注意：Moon 生成的原始分片文件多数不是 Bisect v4 文本，推荐先用 `moon coverage report` 汇总为单文件再解析。

## ⚠️ 常见问题
- **源文件找不到**：确认 `-s/--src` 为项目根（或包含源码的根），本工具已内置 basename 和递归匹配增强。
- **目录输入无效文件**：确保为标准 Bisect 文本；若非标准请先执行 `moon coverage report > bisect.coverage`。
- **权限问题**：确保输出目录可写，必要时 `sudo chmod -R 777 /abs/path/reports`。
- **解析失败（missing header）**：说明输入不是 Bisect v4 文本，请用 `moon coverage report` 导出。

## 📊 报告示例

# 主报告页面显示总体覆盖率和文件列表


# 文件详情页面显示代码行覆盖情况

📞 技术支持
遇到问题请联系：

•
GitHub Issues: https://github.com/PingGuoMiaoMiao/coverage-reporter/issues

•
邮箱: 3226742838@qq.com

💡 提示：使用 --verbose 参数查看详细日志：
```bash
moon run main -c /path/bisect.coverage -s /path/src -o /path/reports -v
```
📜 许可证
本项目采用 Apache-2.0 许可证。详情请参阅 LICENSE。

👋 如果您喜欢这个项目，请给它一个 ⭐！祝编码愉快！🚀