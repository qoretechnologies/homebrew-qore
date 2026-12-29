class QoreJniModule < Formula
  desc "Java Native Interface (JNI) and JVM integration module for Qore"
  homepage "https://qore.org"
  license any_of: ["MIT", "LGPL-2.1-only", "GPL-2.0-or-later"]
  head "https://github.com/qoretechnologies/module-jni.git", branch: "develop"

  depends_on "cmake" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build

  depends_on "openjdk"
  depends_on "qoretechnologies/qore/qore"

  def install
    ENV["JAVA_HOME"] = Language::Java.java_home
    prefix_path = %w[qore openjdk].map { |f| formula_opt_prefix(f) }.join(";")
    args = %W[
      -DCMAKE_PREFIX_PATH=#{prefix_path}
      -DJAVA_HOME=#{ENV["JAVA_HOME"]}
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
    ENV["JAVA_HOME"] = Language::Java.java_home
    ENV["QORE_MODULE_DIR"] = "#{lib}/qore-modules:#{share}/qore-modules"
    (testpath/"jni_test.qr").write <<~QORE
      %requires jni
      printf("%y\\n", get_module_hash().hasKey("jni"));
    QORE
    assert_equal "True", shell_output("#{formula_opt_bin("qore")}/qore #{testpath}/jni_test.qr").strip
  end
end
