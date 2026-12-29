class QoreXmlModule < Formula
  desc "XML, XPath, XSLT, SOAP and WSDL module for Qore"
  homepage "https://qore.org"
  license any_of: ["MIT", "LGPL-2.1-only", "GPL-2.0-or-later"]
  head "https://github.com/qoretechnologies/module-xml.git", branch: "develop"

  depends_on "cmake" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build

  depends_on "openssl@4"
  depends_on "qoretechnologies/qore/qore"

  resource "libxml2" do
    url "https://download.gnome.org/sources/libxml2/2.15/libxml2-2.15.4.tar.xz"
    sha256 "98087fd181d9070724f3fbc65c7377db03038eb92bd882374daff44940138821"
  end

  def install
    libxml2_src = buildpath/"vendor/libxml2"
    resource("libxml2").stage libxml2_src

    prefix_path = %w[qore openssl@4].map { |f| formula_opt_prefix(f) }.join(";")
    args = %W[
      -DCMAKE_PREFIX_PATH=#{prefix_path}
      -DOPENSSL_ROOT_DIR=#{formula_opt_prefix("openssl@4")}
      -DQORE_XML_LIBXML2_PROVIDER=BUNDLED
      -DFETCHCONTENT_SOURCE_DIR_QORE_XML_LIBXML2=#{libxml2_src}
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
    (testpath/"xml_test.qr").write <<~QORE
      %requires xml
      hash<auto> h = parse_xml("<root><item>ok</item></root>");
      printf("%s\\n", h.root.item);
    QORE
    assert_equal "ok", shell_output("#{formula_opt_bin("qore")}/qore #{testpath}/xml_test.qr").strip
  end
end
