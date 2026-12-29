class Norn < Formula
  desc "Self-hosting compiler for a small Common Lisp-style language"
  homepage "https://lesliesrussell.github.io/norn/"
  url "https://github.com/lesliesrussell/norn/archive/refs/tags/v0.3.0.tar.gz"
  sha256 "1a70c051d43c3e32c25776cddd22b4278ff3d3ad03049219550e63a4bca4f056"

  depends_on "just" => :build
  depends_on "python@3.14" => :build
  depends_on :macos

  def install
    ENV.prepend_path "PATH", Formula["python@3.14"].opt_libexec/"bin"
    system "just", "build"

    libexec.install "nornc"
    (libexec/"build").install "build/norn-runtime.o"
    bin.install_symlink libexec/"nornc"
  end

  test do
    assert_equal "nornc #{version}", shell_output("#{bin}/nornc --version").strip
    (testpath/"smoke.norn").write <<~LISP
      (prin1 (+ 20 22))
      (terpri)
    LISP

    system bin/"nornc", "smoke.norn", "-o", "smoke.o"
    assert_predicate testpath/"smoke.o", :file?
    system bin/"nornc", "smoke.norn", "-o", "smoke"
    assert_equal "42\n", shell_output("./smoke")
  end
end
