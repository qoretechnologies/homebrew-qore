class QoreProjModule < Formula
  desc "PROJ coordinate transformation module for Qore"
  homepage "https://qore.org"
  license any_of: ["MIT", "LGPL-2.1-only", "GPL-2.0-or-later"]
  head "https://github.com/qoretechnologies/module-proj.git", branch: "develop"

  depends_on "cmake" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build

  depends_on "proj"
  depends_on "qoretechnologies/qore/qore"
  depends_on "qoretechnologies/qore/qore-geos-module"

  def install
    prefix_path = %w[qore proj].map { |f| formula_opt_prefix(f) }.join(";")
    module_path = [
      "#{buildpath}/qlib",
      "#{buildpath}/build/qlib-qmod",
      "#{buildpath}/build",
      "#{formula_opt_prefix("qore-geos-module")}/lib/qore-modules",
    ].join(":")
    qm_env = [
      "QORE_MODULE_DIR=#{module_path}",
      "QORE_INCLUDE_DIR=",
      "LD_LIBRARY_PATH=#{buildpath}/build:#{formula_opt_prefix("qore")}/lib",
    ].join(";")
    args = %W[
      -DCMAKE_PREFIX_PATH=#{prefix_path}
      -DQORE_QM_METADATA_ENV=#{qm_env}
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
    ENV["QORE_MODULE_DIR"] = "#{lib}/qore-modules:#{share}/qore-modules:" \
                             "#{formula_opt_prefix("qore-geos-module")}/lib/qore-modules"
    (testpath/"proj_test.qr").write <<~QORE
      %requires proj
      printf("%y\n", get_module_hash().hasKey("proj"));
    QORE
    assert_equal "True", shell_output("#{formula_opt_bin("qore")}/qore #{testpath}/proj_test.qr").strip
  end
end
