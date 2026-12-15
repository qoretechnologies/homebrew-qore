class Qore < Formula
  desc "Multithreaded, sandboxable programming language with LLVM JIT and AOT compilation"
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
  depends_on "icu4c"
  depends_on "krb5"
  depends_on "libnghttp2"
  depends_on "libyaml"
  depends_on "llvm"
  depends_on "lz4"
  depends_on "mpfr"
  depends_on "openssl@3"
  depends_on "pcre2"
  depends_on "tree-sitter"
  depends_on "utf8proc"
  depends_on "zstd"

  uses_from_macos "bzip2"
  uses_from_macos "libiconv"
  uses_from_macos "zlib"

  # Qore's build takes ngtcp2 and nghttp3 (QUIC and HTTP/3) from the system only when they are built with the same
  # OpenSSL as Qore; Homebrew's libngtcp2 and libnghttp3 use openssl@4, and one process must not load both OpenSSL
  # versions, so Qore builds them from these pinned sources against openssl@3.  The versions and checksums are those
  # of cmake/third-party-sources.cmake in the Qore source tree: update them together.  tree-sitter is the fallback
  # of the astparser module for a Homebrew tree-sitter older than the version that Qore pins.
  resource "ngtcp2" do
    url "https://github.com/ngtcp2/ngtcp2/releases/download/v1.25.0/ngtcp2-1.25.0.tar.xz"
    sha256 "2a34d2484ba17847a5d11965704e9dd0fac4c6d8efc75ffe1ec7de66d8c6b6fb"
  end

  resource "nghttp3" do
    url "https://github.com/ngtcp2/nghttp3/releases/download/v1.18.0/nghttp3-1.18.0.tar.xz"
    sha256 "aad782c23d3f01bd4bb52c8bac7a553b631ef8115fd1612703df6183449fef19"
  end

  resource "tree-sitter" do
    url "https://github.com/tree-sitter/tree-sitter/archive/refs/tags/v0.26.13.tar.gz"
    sha256 "ece24c3c5e2a76384075e830c7139b59fce8fb01e4ef8436fab08bbe10444c89"
  end

  def install
    # Homebrew builds without network access: Qore fetches the third-party sources that the system does not provide
    # from a mirror (<mirror>/<name>/<version>/<file>, SHA-256 verified), here a local one made of the resources
    # above.  A source missing from it fails the build instead of being downloaded.
    mirror = buildpath/"third-party-mirror"
    resources.each do |r|
      dir = mirror/r.name/r.version.to_s
      dir.mkpath
      cp r.cached_download, dir/File.basename(r.url)
    end

    args = %W[
      -DSINGLE_COMPILATION_UNIT=ON
      -DQORE_THIRD_PARTY_MIRROR=file://#{mirror}
      -DCMAKE_PREFIX_PATH=#{Formula["llvm"].opt_prefix};#{Formula["openssl@3"].opt_prefix};#{Formula["icu4c"].opt_prefix}
      -DOPENSSL_ROOT_DIR=#{Formula["openssl@3"].opt_prefix}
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

    # standard modules load (AOT-compiled at build time)
    (testpath/"mods.qr").write <<~QORE
      %requires json
      %requires yaml
      printf("%s\\n", make_json({"a": 1}));
    QORE
    assert_equal '{"a":1}', shell_output("#{bin}/qore #{testpath}/mods.qr").strip
  end
end
