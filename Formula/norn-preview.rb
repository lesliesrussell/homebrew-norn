class NornPreview < Formula
  desc "Preview of the Norn compiler with modules and package tooling"
  homepage "https://lesliesrussell.github.io/norn/"
  url "https://github.com/lesliesrussell/norn/archive/cbd8cfd8586a0074e15c189700fa3b6d5fa39800.tar.gz"
  version "0.3.0.20261230"
  sha256 "88e4a54d496683cd8f66eda05f6f8d47e7114cfa08755e0449288d586c430ac5"

  keg_only "it is a preview with the same commands as stable Norn"

  depends_on "just" => :build
  depends_on "python@3.14"
  depends_on :macos

  def install
    python = Formula["python@3.14"]
    ENV.prepend_path "PATH", python.opt_libexec/"bin"
    system "just", "install", prefix
    inreplace libexec/"norn/norn", "#!/usr/bin/env python3", "#!#{python.opt_bin}/python3.14"
  end

  test do
    upstream = testpath/"upstream"
    modules = upstream/"libraries/core/src/modules"
    modules.mkpath
    (upstream/"norn.project").write <<~LISP
      (package greeting
        (version "1.0.0")
        (public-modules (main (core main))))
    LISP
    (modules/"main.norn").write <<~LISP
      (export answer)
      (defun answer () 42)
    LISP
    system "git", "-C", upstream, "init", "-q"
    system "git", "-C", upstream, "add", "."
    system "git", "-C", upstream, "-c", "user.name=Norn test", "-c", "user.email=test@example.invalid",
           "-c", "commit.gpgsign=false", "commit", "-qm", "Package fixture"
    system "git", "-C", upstream, "tag", "v1.0.0"

    (testpath/"norn.project").write '(project smoke (registry "norn.registry"))'
    (testpath/"norn.registry").write <<~LISP
      (registry (format 1)
        (packages (greeting :version "1.0.0" :source (git "upstream"))))
    LISP
    (testpath/"src").mkpath
    (testpath/"src/main.norn").write <<~LISP
      (import greeting:main :as greeting)
      (prin1 (greeting:answer))
      (terpri)
    LISP

    assert_equal "(import greeting:main :as main)\n", shell_output("#{bin}/norn add greeting:main")
    assert_path_exists testpath/"norn.lock"
    (testpath/"norn.registry").unlink
    upstream.rename(testpath/"upstream-unavailable")
    system bin/"nornc", "src/main.norn", "-o", "smoke"
    assert_equal "42\n", shell_output("./smoke")
  end
end
