class QoreXmlModule < Formula
  desc "XML, XPath, XSLT, SOAP and WSDL module for Qore"
  homepage "https://qore.org"
  license any_of: ["MIT", "LGPL-2.1-only", "GPL-2.0-or-later"]
  head "https://github.com/qoretechnologies/module-xml.git", branch: "develop"

  depends_on "cmake" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build

  depends_on "libxml2"
  depends_on "openssl@4"
  depends_on "qoretechnologies/qore/qore"

  def install
    prefix_path = %w[qore openssl@4 libxml2].map { |f| formula_opt_prefix(f) }.join(";")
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
    (testpath/"xml_test.qr").write <<~QORE
      %requires xml
      hash<auto> h = parse_xml("<root><item>ok</item></root>");
      printf("%s\\n", h.root.item);
    QORE
    assert_equal "ok", shell_output("#{formula_opt_bin("qore")}/qore #{testpath}/xml_test.qr").strip
  end
end
