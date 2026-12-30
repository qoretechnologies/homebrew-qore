class OnnxruntimeWebgpu < Formula
  desc "Cross-platform ML scoring engine with WebGPU and CoreML support"
  homepage "https://onnxruntime.ai/"
  url "https://github.com/microsoft/onnxruntime/releases/download/v1.32.0/onnxruntime-osx-arm64-1.32.0.tgz"
  sha256 "8ddca23f532b9d4fbb279ba9b08dab6c0ac94fdc9aec2eb44a1db7049216c043"
  license "MIT"

  keg_only "it conflicts with onnxruntime"

  depends_on arch: :arm64

  def install
    (include/"onnxruntime").install Dir["include/*.h"]
    lib.install "lib/libonnxruntime.#{version}.dylib"
    dylib = lib/"libonnxruntime.#{version}.dylib"
    system "install_name_tool", "-id", "#{opt_lib}/libonnxruntime.#{version}.dylib", dylib
    lib.install_symlink "libonnxruntime.#{version}.dylib" => "libonnxruntime.1.dylib"
    lib.install_symlink "libonnxruntime.#{version}.dylib" => "libonnxruntime.dylib"

    (lib/"pkgconfig/libonnxruntime.pc").write <<~PC
      prefix=#{opt_prefix}
      libdir=${prefix}/lib
      includedir=${prefix}/include/onnxruntime

      Name: onnxruntime
      Description: ONNX Runtime with WebGPU and CoreML execution providers
      URL: https://github.com/microsoft/onnxruntime
      Version: #{version}
      Libs: -L${libdir} -lonnxruntime
      Cflags: -I${includedir}
    PC
  end

  test do
    (testpath/"test.c").write <<~C
      #include <onnxruntime_c_api.h>
      #include <stdio.h>
      int main(void) {
        const OrtApiBase *base = OrtGetApiBase();
        if (!base || !base->GetVersionString) return 1;
        printf("%s\\n", base->GetVersionString());
        return 0;
      }
    C
    system ENV.cc, "test.c", "-I#{include}/onnxruntime", "-L#{lib}", "-lonnxruntime",
           "-Wl,-rpath,#{lib}", "-o", "test"
    assert_match version.to_s, shell_output("./test")
  end
end
