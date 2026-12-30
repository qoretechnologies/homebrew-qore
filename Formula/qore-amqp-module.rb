class QoreAmqpModule < Formula
  desc "AMQP 1.0 messaging module for Qore"
  homepage "https://qore.org"
  license any_of: ["MIT", "LGPL-2.1-only", "GPL-2.0-or-later"]
  head "https://github.com/qoretechnologies/module-amqp.git", branch: "develop"

  depends_on "cmake" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build
  depends_on "python@3.14" => :build

  depends_on "libuv"
  depends_on "openssl@3"
  depends_on "qoretechnologies/qore/qore"

  resource "qpid-proton" do
    url "https://github.com/apache/qpid-proton/archive/refs/tags/0.40.0.tar.gz"
    sha256 "f3dcd30e85626d8eff13a98009f0b75b2a4d0cbf91520830a67202157dc63d6d"
  end

  def install
    resource("qpid-proton").stage do
      proton_args = %W[
        -DCMAKE_INSTALL_PREFIX=#{libexec}
        -DCMAKE_INSTALL_LIBDIR=lib
        -DCMAKE_INSTALL_RPATH=#{libexec}/lib
        -DBUILD_CPP=ON
        -DBUILD_PYTHON=OFF
        -DBUILD_RUBY=OFF
        -DBUILD_EXAMPLES=OFF
        -DBUILD_TESTING=OFF
        -DENABLE_WARNING_ERROR=OFF
        -DENABLE_BENCHMARKS=OFF
        -DENABLE_FUZZ_TESTING=OFF
        -DOPENSSL_ROOT_DIR=#{formula_opt_prefix("openssl@3")}
      ]
      system "cmake", "-S", ".", "-B", "build", "-G", "Ninja", *proton_args, *std_cmake_args(install_prefix: libexec)
      system "cmake", "--build", "build"
      system "cmake", "--install", "build"
    end

    ENV.prepend_path "PKG_CONFIG_PATH", libexec/"lib/pkgconfig"
    prefix_path = [
      libexec.to_s,
      *%w[qore libuv openssl@3].map { |f| formula_opt_prefix(f) },
    ].join(";")
    args = %W[
      -DCMAKE_PREFIX_PATH=#{prefix_path}
      -DCMAKE_INSTALL_RPATH=#{libexec}/lib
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
    (testpath/"amqp_test.qr").write <<~QORE
      %requires amqp
      printf("%y\n", get_module_hash().hasKey("amqp"));
    QORE
    assert_equal "True", shell_output("#{formula_opt_bin("qore")}/qore #{testpath}/amqp_test.qr").strip
  end
end
