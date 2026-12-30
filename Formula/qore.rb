class Qore < Formula
  desc "Multithreaded, sandboxable programming language with LLVM JIT and AOT"
  homepage "https://qore.org"
  license any_of: ["MIT", "LGPL-2.1-only", "GPL-2.0-or-later"]
  # Qore 3.0 has no release yet: until it does, the tap builds the development branch
  # (brew install --HEAD qoretechnologies/qore/qore). At the 3.0.0 release, add:
  #   url "https://github.com/qoretechnologies/qore/releases/download/release-3.0.0/qore-3.0.0.tar.bz2"
  #   sha256 "<sha256 of the release archive>"
  head "https://github.com/qoretechnologies/qore.git", branch: "develop"

  depends_on "bison" => :build
  depends_on "cmake" => :build
  depends_on "flex" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build

  depends_on "apache-arrow"
  depends_on "brotli"
  depends_on "c-ares"
  depends_on "eigen"
  depends_on "gmp"
  depends_on "icu4c@79"
  depends_on "krb5"
  depends_on "libnghttp2"
  depends_on "libnghttp3"
  depends_on "libngtcp2"
  depends_on "libyaml"
  depends_on "llvm"
  depends_on "lz4"
  depends_on "mongo-c-driver"
  depends_on "mpfr"
  # one OpenSSL for the whole process: apache-arrow, libngtcp2 and libnghttp3 use openssl@4
  depends_on "openssl@4"
  depends_on "pcre2"
  depends_on "protobuf"
  depends_on "tree-sitter"
  depends_on "utf8proc"
  depends_on "zstd"

  uses_from_macos "bzip2"
  uses_from_macos "libiconv"
  uses_from_macos "zlib"

  on_arm do
    depends_on "qoretechnologies/qore/onnxruntime-webgpu"
  end

  on_intel do
    depends_on "onnxruntime"
  end

  def install
    ort_formula = Hardware::CPU.arm? ? "onnxruntime-webgpu" : "onnxruntime"
    ort_prefix = formula_opt_prefix(ort_formula)
    ENV.prepend_path "PKG_CONFIG_PATH", "#{ort_prefix}/lib/pkgconfig"
    prefix_path = [
      formula_opt_prefix("llvm"),
      ort_prefix,
      formula_opt_prefix("openssl@4"),
      formula_opt_prefix("icu4c"),
    ].join(";")
    # Homebrew builds without network access: QORE_REQUIRE_SYSTEM_DEPENDENCIES makes a dependency missing from the
    # formula fail the configuration instead of starting a download of its fallback source.
    args = %W[
      -DSINGLE_COMPILATION_UNIT=ON
      -DQORE_REQUIRE_SYSTEM_DEPENDENCIES=ON
      -DQORE_WITH_ONNXRUNTIME=ON
      -DQORE_REQUIRE_ONNXRUNTIME=ON
      -DCMAKE_PREFIX_PATH=#{prefix_path}
      -DOPENSSL_ROOT_DIR=#{formula_opt_prefix("openssl@4")}
    ]

    system "cmake", "-S", ".", "-B", "build", "-G", "Ninja", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"hello.qr").write <<~QORE
      list<int> squares = map $1 * $1, (1, 2, 3);
      printf("%s\\n", squares.join(","));
    QORE
    assert_equal "1,4,9", shell_output("#{bin}/qore #{testpath}/hello.qr").strip

    # the LLVM-backed execution modes
    %w[ir jit].each do |mode|
      assert_equal "1,4,9", shell_output("#{bin}/qore --exec-mode=#{mode} #{testpath}/hello.qr").strip
    end

    # bundled and standard modules load (the standard modules are AOT-compiled at build time)
    (testpath/"mods.qr").write <<~QORE
      %requires json
      %requires yaml
      %requires mongodb
      %requires MongoDbDataProvider
      printf("%s\\n", make_json({"a": 1}));
    QORE
    assert_equal '{"a":1}', shell_output("#{bin}/qore #{testpath}/mods.qr").strip

    # ml ONNX Runtime and tokenizer support
    required_providers = if Hardware::CPU.arm?
      '("WebGpuExecutionProvider", "CoreMLExecutionProvider", "CPUExecutionProvider")'
    else
      '("CPUExecutionProvider",)'
    end
    (testpath/"ml_onnx.qr").write <<~QORE
      %requires ml
      %requires tokenizer
      auto caps = ML::ml_get_capabilities();
      if (!caps.has_onnx) {
          throw "TEST-ERROR", sprintf("missing ONNX support: %y", caps);
      }
      list<string> req = #{required_providers};
      foreach string p in (req) {
          if (!inlist(p, caps.onnx_providers)) {
              throw "TEST-ERROR", sprintf("missing provider %y in %y", p, caps.onnx_providers);
          }
      }
      printf("ONNX_OK\\n");
    QORE
    assert_equal "ONNX_OK", shell_output("#{bin}/qore #{testpath}/ml_onnx.qr").strip
  end
end
