class QoreSsh2Module < Formula
  desc "SSH2 and SFTP client module for Qore"
  homepage "https://qore.org"
  license any_of: ["MIT", "LGPL-2.1-only", "GPL-2.0-or-later"]
  head "https://github.com/qoretechnologies/module-ssh2.git", branch: "develop"

  depends_on "cmake" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build

  depends_on "libssh2"
  depends_on "openssl@4"
  depends_on "qoretechnologies/qore/qore"

  def install
    prefix_path = %w[qore libssh2 openssl@4].map { |f| formula_opt_prefix(f) }.join(";")
    args = %W[
      -DCMAKE_PREFIX_PATH=#{prefix_path}
      -DOPENSSL_ROOT_DIR=#{formula_opt_prefix("openssl@4")}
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
    (testpath/"ssh2_test.qr").write <<~QORE
      %requires ssh2
      printf("%y\\n", get_module_hash().hasKey("ssh2"));
    QORE
    assert_equal "True", shell_output("#{formula_opt_bin("qore")}/qore #{testpath}/ssh2_test.qr").strip
  end
end
