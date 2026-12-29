class QoreSqlite3Module < Formula
  desc "SQLite3 database driver module for Qore"
  homepage "https://qore.org"
  license any_of: ["MIT", "LGPL-2.1-only", "GPL-2.0-or-later"]
  head "https://github.com/qoretechnologies/module-sqlite3.git", branch: "develop"

  depends_on "cmake" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build

  depends_on "qoretechnologies/qore/qore"
  depends_on "sqlite"

  def install
    prefix_path = %w[qore sqlite].map { |f| formula_opt_prefix(f) }.join(";")
    args = %W[
      -DCMAKE_PREFIX_PATH=#{prefix_path}
      -DQORE_MODULE_DIR=#{lib}/qore-modules
      -DQORE_USER_MODULE_DIR=#{share}/qore-modules
      -DQORE_METADATA_DIR_OVERRIDE=#{share}/qore/metadata
      -DQORE_CATALOG_DIR=#{share}/qore/i18n
      -DQORE_DOXYGEN_MODULE_TAG_DIR=#{share}/qore/module-tags
    ]

    system "cmake", "-S", ".", "-B", "build", "-G", "Ninja", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    ENV["QORE_MODULE_DIR"] = "#{lib}/qore-modules:#{share}/qore-modules"
    (testpath/"sqlite3_test.qr").write <<~QORE
      %requires sqlite3
      Datasource ds("sqlite3", NOTHING, NOTHING, ":memory:");
      ds.exec("create table t (v integer)");
      ds.exec("insert into t values (42)");
      ds.commit();
      printf("%d\\n", ds.selectRow("select v from t").v);
    QORE
    assert_equal "42", shell_output("#{formula_opt_bin("qore")}/qore #{testpath}/sqlite3_test.qr").strip
  end
end
