# 📊 moon_cove_report: MoonBit Coverage report generation tool

[English](https://github.com/PingGuoMiaoMiao/moon_cove_report/blob/main/README.md) |[简体中文](https://github.com/PingGuoMiaoMiao/moon_cove_report/blob/main/README_zh_CN.md)

[![Build Status](https://img.shields.io/github/actions/workflow/status//PingGuoMiaoMiao/moon_cove_report/check.yaml)](https://github.com//PingGuoMiaoMiao/moon_cove_report/actions)
[![License](https://img.shields.io/github/license//PingGuoMiaoMiao/moon_cove_report)](LICENSE)



🚀 **Main features**

- 📊 ​​Coverage Visualization​​ - Generates detailed HTML coverage reports

- 📁 ​​Multi-file support​​ - handle coverage data for large projects

- 🔍 ​​Smart path resolution​​ - automatically matching source file paths

- 📝 ​​Detailed Reporting​​ - Provides file-level and line-level coverage details


## 📥 Install
# Clone project

```bash
git clone https://github.com/yourusername/coverage-reporter.git
cd coverage-reporter
```

# Install dependencies
```bash
moon update
```

## 🏃 Quick Start
- Export Bisect textual coverage (recommended)
```bash
moon coverage report > /absolute/path/to/bisect.coverage
```
- Generate HTML report (positional args)
```bash
moon run main /absolute/path/to/bisect.coverage /absolute/path/to/src /absolute/path/to/reports
```
- Generate HTML report (flags, equivalent)
```bash
moon run main -c /absolute/path/to/bisect.coverage -s /absolute/path/to/src -o /absolute/path/to/reports
```
- Additionally print aggregated coverage for a directory (e.g. core)
```bash
moon run main -c /path/bisect.coverage -s /path/src -o /path/reports -d /path/core
```

## ⚙️ Parameters
| Param / Flag         | Description                         | Example                      |
|----------------------|-------------------------------------|------------------------------|
| coverage_path / -c   | Bisect coverage file or directory   | /abs/path/bisect.coverage    |
| source_dir   / -s    | Source directory                    | /abs/path/src                |
| output_dir   / -o    | Output directory                    | /abs/path/reports            |
| dir_coverage / -d    | Aggregate coverage for this dir     | /abs/path/core               |
| --verbose    / -v    | Verbose logging (optional)          |                              |

reports/

## 🔍 View report
# After the report is generated, open the index.html file in the output directory：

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

## 🛠️ Advanced
- Use a directory as coverage input (auto merges .txt/.lcov inside)
```bash
moon run main -c /abs/path/coverage_dir -s /abs/path/src -o /abs/path/reports
```
Note: Moon’s raw split files are often not Bisect v4 text. Prefer exporting a single Bisect file via `moon coverage report` first.

## ⚠️ FAQ
- **Source file not found**: ensure `-s/--src` points to your project root (or source root); resolver includes basename + recursive search.
- **Invalid directory inputs**: make sure inputs are standard Bisect text; otherwise run `moon coverage report > bisect.coverage` first.
- **Permission error**: ensure output dir is writable; if needed `sudo chmod -R 777 /abs/path/reports`.
- **Parsing failed (missing header)**: input is not Bisect v4 text; export with `moon coverage report`.

## 📊 Report Example

# The main report page shows the overall coverage and file list


# File details page displays code line coverage

📞 Technical support
If you have any questions, please contact:

•
GitHub Issues: https://github.com/PingGuoMiaoMiao/coverage-reporter/issues

•
Mail: 3226742838@qq.com

💡 Tip: Use --verbose for detailed logs:
```bash
moon run main -c /path/bisect.coverage -s /path/src -o /path/reports -v
```
📜 license
This project is licensed under the Apache 2.0 License. See LICENSE for details.

👋 If you like this project, please give it a ⭐! Happy coding! 🚀