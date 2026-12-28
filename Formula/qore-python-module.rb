class QorePythonModule < Formula
  desc "Python 3 embedding and interoperability module for Qore"
  homepage "https://qore.org"
  license any_of: ["MIT", "LGPL-2.1-only", "GPL-2.0-or-later"]
  head "https://github.com/qoretechnologies/module-python.git", branch: "develop"

  depends_on "cmake" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build

  depends_on "python@3.14"
  depends_on "qoretechnologies/qore/qore"

  def install
    python3 = Formula["python@3.14"].opt_bin/"python3.14"
    prefix_path = %w[qore python@3.14].map { |f| formula_opt_prefix(f) }.join(";")
    args = %W[
      -DCMAKE_PREFIX_PATH=#{prefix_path}
      -DPython3_EXECUTABLE=#{python3}
      -DQORE_MODULES_DIR=#{lib}/qore-modules
      -DQORE_USER_MODULES_DIR=#{share}/qore-modules
    ]

    system "cmake", "-S", ".", "-B", "build", "-G", "Ninja", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    ENV["QORE_MODULE_DIR"] = "#{lib}/qore-modules:#{share}/qore-modules"
    (testpath/"python_test.qr").write <<~QORE
      %requires python
      printf("%y\\n", get_module_hash().hasKey("python"));
    QORE
    assert_equal "true", shell_output("#{Formula["qore"].opt_bin}/qore #{testpath}/python_test.qr").strip
  end
end
