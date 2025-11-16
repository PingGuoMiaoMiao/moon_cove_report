///|
///|
fn main {
  // 获取命令行参数
  let argv = @sys.get_cli_args()
  let prog = if argv.length() > 0 { argv[0] } else { "main" }
  let coverage_ref : Ref[String] = @ref.new("")
  let src_ref : Ref[String] = @ref.new("")
  let out_ref : Ref[String] = @ref.new("")
  let dircov_ref : Ref[String] = @ref.new("")
  let verbose_ref : Ref[Bool] = @ref.new(false)

  let usage =
    "Coverage report tool\n" +
    "Usage:\n" +
    "  " + prog + " -c <coverage_path> -s <source_dir> -o <output_dir> [-d <dir_to_aggregate>] [-v]\n" +
    "  " + prog + " <coverage_path> <source_dir> <output_dir> [<dir_to_aggregate>]\n"
  // 简易参数解析（兼容 flags 与位置参数）
  let rest_args : Array[String] = []
  let mut i = 1
  while i < argv.length() {
    let a = argv[i]
    if a == "-c" || a == "--coverage" {
      if i + 1 >= argv.length() {
        println("❌ Missing value for " + a + "\n" + usage)
        @sys.exit(1)
      }
      coverage_ref.val = argv[i + 1]
      i += 2
      continue
    }
    if a == "-s" || a == "--src" {
      if i + 1 >= argv.length() {
        println("❌ Missing value for " + a + "\n" + usage)
        @sys.exit(1)
      }
      src_ref.val = argv[i + 1]
      i += 2
      continue
    }
    if a == "-o" || a == "--out" {
      if i + 1 >= argv.length() {
        println("❌ Missing value for " + a + "\n" + usage)
        @sys.exit(1)
      }
      out_ref.val = argv[i + 1]
      i += 2
      continue
    }
    if a == "-d" || a == "--dir-coverage" {
      if i + 1 >= argv.length() {
        println("❌ Missing value for " + a + "\n" + usage)
        @sys.exit(1)
      }
      dircov_ref.val = argv[i + 1]
      i += 2
      continue
    }
    if a == "-v" || a == "--verbose" {
      verbose_ref.val = true
      i += 1
      continue
    }
    // 非选项，作为位置参数
    rest_args.push(a)
    i += 1
  }
  if coverage_ref.val.is_empty() && rest_args.length() >= 1 {
    coverage_ref.val = rest_args[0]
  }
  if src_ref.val.is_empty() && rest_args.length() >= 2 {
    src_ref.val = rest_args[1]
  }
  if out_ref.val.is_empty() && rest_args.length() >= 3 {
    out_ref.val = rest_args[2]
  }
  if dircov_ref.val.is_empty() && rest_args.length() >= 4 {
    dircov_ref.val = rest_args[3]
  }
  if coverage_ref.val.is_empty() || src_ref.val.is_empty() || out_ref.val.is_empty() {
    println(usage)
    @sys.exit(1)
  }
  let coverage_path = coverage_ref.val
  let source_dir = src_ref.val
  let output_dir = out_ref.val
  if verbose_ref.val {
    println("Processing coverage report:")
    println("Coverage file: " + coverage_path)
    println("Source directory: " + source_dir)
    println("Output directory: " + output_dir)
  }

  // 确保输出目录存在
  match @cove.ensure_output_dir_exists(output_dir) {
    Ok(_) => ()
    Err(msg) => {
      println("❌ Error creating output directory: " + msg)
      @sys.exit(1)
    }
  }

  // 读取覆盖率文件（目录或单文件）
  let mut merged_opt : @cove.CoverageData? = None
  let dir_read = try {
    let entries = @fs.read_dir(coverage_path)
    println("📁 Coverage input is a directory, merging all files: " + coverage_path)
    for entry in entries {
      // 只处理 .txt 或 .lcov（保守匹配）
      let full_path = @cove.join_path(coverage_path, entry)
      if !(full_path.has_suffix(".txt") || full_path.has_suffix(".lcov")) {
        continue
      }
      match @cove.read_coverage_file(full_path) {
        Err(msg) => println("⚠️ Skip invalid coverage file: " + full_path + " (" + msg + ")")
        Ok(data) =>
          merged_opt = match merged_opt {
            None => Some(data)
            Some(acc) => Some(@cove.merge_coverage(acc, data))
          }
      }
    }
    true
  } catch {
    IOError(_) => false
  }
  if dir_read {
    match merged_opt {
      None => {
        println("❌ No valid coverage files found in directory: " + coverage_path)
        @sys.exit(1)
      }
      Some(coverage_data) => {
        println(
          "✅ Successfully merged coverage data for " +
          coverage_data.files.length().to_string() +
          " files",
        )

        // 加载源代码文件 - 使用改进的函数
        println("🔄 加载源代码文件...")
        let source_files = @cove.load_source_files(coverage_data, source_dir)
        println("✅ 加载 " + source_files.length().to_string() + " 个源文件")

        // 如果加载的源文件数量少于覆盖率文件数量，尝试备用方法
        if source_files.length() < coverage_data.files.length() {
          println("⚠️ 警告: 部分源文件未找到，尝试备用方法...")

          // 尝试使用相对路径
          let relative_source_dir = "src" // 或者从覆盖率数据中推断
          let alt_source_files = @cove.load_source_files(
            coverage_data, relative_source_dir,
          )

          // 合并找到的源文件
          alt_source_files.each(fn(filename : String, content : String) {
            if !source_files.contains(filename) {
              source_files.set(filename, content)
              println("✅ 备用方法找到文件: " + filename)
            }
          })
          println("🔄 最终加载 " + source_files.length().to_string() + " 个源文件")
        }

        // 生成行视图
        let views = @cove.map_to_line_view(coverage_data, source_files)
        println(
          "✅ Created coverage views for " + views.length().to_string() + " files",
        )

        // 计算总体覆盖率
        let overall_coverage = @cove.get_overall_coverage(coverage_data)
        println("📊 Overall coverage: " + overall_coverage.to_string() + "%")

        // 若提供目录聚合，计算并输出该目录覆盖率
        if !dircov_ref.val.is_empty() {
          let target_dir = dircov_ref.val
          let (dir_percent, dir_cov, dir_total) =
            @cove.get_directory_coverage(coverage_data, target_dir)
          println(
            "📁 Directory coverage for \"" + target_dir + "\": " +
            dir_percent.to_string() + "% (" + dir_cov.to_string() + "/" +
            dir_total.to_string() + ")",
          )
        }

        // 生成主HTML报告
        let main_report_html = @cove.generate_main_report(views, coverage_data)
        println("🖥️ Generated main HTML report")

        // 保存主报告
        let main_report_path = @cove.join_path(output_dir, "index.html")
        match @cove.save_report(main_report_html, main_report_path) {
          Err(msg) => {
            println("❌ Error saving main report: " + msg)
            @sys.exit(1)
          }
          Ok(_) =>
            println("✅ Main report successfully saved to: " + main_report_path)
        }

        // 为每个文件生成详细报告
        let mut current_view = views
        while current_view.length() > 0 {
          match current_view.head() {
            Some(view) => {
              let detail_report_html = @cove.generate_file_detail_report(
                view, coverage_data,
              )

              // 生成安全的文件名
              let safe_filename = @cove.generate_safe_filename(view.filename)
              let detail_report_path = @cove.join_path(output_dir, safe_filename)
              match @cove.save_report(detail_report_html, detail_report_path) {
                Err(msg) =>
                  println(
                    "❌ Error saving detail report for " + view.filename + ": " +
                    msg,
                  )
                Ok(_) =>
                  println(
                    "✅ Detail report successfully saved to: " +
                    detail_report_path,
                  )
              }
              current_view = current_view.unsafe_tail()
            }
            None => break
          }
        }
        println("🎉 Coverage report generation complete!")
        @sys.exit(0)
      }
    }
  } else {
    // 单文件模式
    match @cove.read_coverage_file(coverage_path) {
      Err(msg) => {
        println("❌ Error reading coverage file: " + msg)
        @sys.exit(1)
      }
      Ok(coverage_data) => {
        println(
          "✅ Successfully read coverage data for " +
          coverage_data.files.length().to_string() +
          " files",
        )

        // 加载源代码文件 - 使用改进的函数
        println("🔄 加载源代码文件...")
        let source_files = @cove.load_source_files(coverage_data, source_dir)
        println("✅ 加载 " + source_files.length().to_string() + " 个源文件")

        // 如果加载的源文件数量少于覆盖率文件数量，尝试备用方法
        if source_files.length() < coverage_data.files.length() {
          println("⚠️ 警告: 部分源文件未找到，尝试备用方法...")

          // 尝试使用相对路径
          let relative_source_dir = "src" // 或者从覆盖率数据中推断
          let alt_source_files = @cove.load_source_files(
            coverage_data, relative_source_dir,
          )

          // 合并找到的源文件
          alt_source_files.each(fn(filename : String, content : String) {
            if !source_files.contains(filename) {
              source_files.set(filename, content)
              println("✅ 备用方法找到文件: " + filename)
            }
          })
          println("🔄 最终加载 " + source_files.length().to_string() + " 个源文件")
        }

        // 生成行视图
        let views = @cove.map_to_line_view(coverage_data, source_files)
        println(
          "✅ Created coverage views for " + views.length().to_string() + " files",
        )

        // 计算总体覆盖率
        let overall_coverage = @cove.get_overall_coverage(coverage_data)
        println("📊 Overall coverage: " + overall_coverage.to_string() + "%")

        if !dircov_ref.val.is_empty() {
          let target_dir = dircov_ref.val
          let (dir_percent, dir_cov, dir_total) =
            @cove.get_directory_coverage(coverage_data, target_dir)
          println(
            "📁 Directory coverage for \"" + target_dir + "\": " +
            dir_percent.to_string() + "% (" + dir_cov.to_string() + "/" +
            dir_total.to_string() + ")",
          )
        }

        // 生成主HTML报告
        let main_report_html = @cove.generate_main_report(views, coverage_data)
        println("🖥️ Generated main HTML report")

        // 保存主报告
        let main_report_path = @cove.join_path(output_dir, "index.html")
        match @cove.save_report(main_report_html, main_report_path) {
          Err(msg) => {
            println("❌ Error saving main report: " + msg)
            @sys.exit(1)
          }
          Ok(_) =>
            println("✅ Main report successfully saved to: " + main_report_path)
        }

        // 为每个文件生成详细报告
        let mut current_view = views
        while current_view.length() > 0 {
          match current_view.head() {
            Some(view) => {
              let detail_report_html = @cove.generate_file_detail_report(
                view, coverage_data,
              )

              // 生成安全的文件名
              let safe_filename = @cove.generate_safe_filename(view.filename)
              let detail_report_path = @cove.join_path(output_dir, safe_filename)
              match @cove.save_report(detail_report_html, detail_report_path) {
                Err(msg) =>
                  println(
                    "❌ Error saving detail report for " + view.filename + ": " +
                    msg,
                  )
                Ok(_) =>
                  println(
                    "✅ Detail report successfully saved to: " +
                    detail_report_path,
                  )
              }
              current_view = current_view.unsafe_tail()
            }
            None => break
          }
        }
        println("🎉 Coverage report generation complete!")
        @sys.exit(0)
      }
    }
  }
}
