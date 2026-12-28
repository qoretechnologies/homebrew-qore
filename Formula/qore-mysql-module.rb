class QoreMysqlModule < Formula
  desc "MySQL and MariaDB database driver module for Qore"
  homepage "https://qore.org"
  license any_of: ["MIT", "LGPL-2.1-only", "GPL-2.0-or-later"]
  head "https://github.com/qoretechnologies/module-mysql.git", branch: "develop"

  depends_on "cmake" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build

  depends_on "mariadb-connector-c"
  depends_on "openssl@4"
  depends_on "qoretechnologies/qore/qore"

  def install
    prefix_path = %w[qore mariadb-connector-c openssl@4].map { |f| formula_opt_prefix(f) }.join(";")
    args = %W[
      -DCMAKE_PREFIX_PATH=#{prefix_path}
      -DOPENSSL_ROOT_DIR=#{formula_opt_prefix("openssl@4")}
      -DQORE_MODULES_DIR=#{lib}/qore-modules
      -DQORE_USER_MODULES_DIR=#{share}/qore-modules
    ]

    system "cmake", "-S", ".", "-B", "build", "-G", "Ninja", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    ENV["QORE_MODULE_DIR"] = "#{lib}/qore-modules:#{share}/qore-modules"
    (testpath/"mysql_test.qr").write <<~QORE
      %requires mysql
      printf("%y\\n", get_module_hash().hasKey("mysql"));
    QORE
    assert_equal "true", shell_output("#{Formula["qore"].opt_bin}/qore #{testpath}/mysql_test.qr").strip
  end
end
