class Norn < Formula
  desc "Self-hosting Lisp compiler with modules and package tooling"
  homepage "https://lesliesrussell.github.io/norn/"
  url "https://github.com/lesliesrussell/norn/archive/48f6948ae22e2e670bb0b748c96172c584ca7186.tar.gz"
  version "0.3.0.20261231.2"
  sha256 "29bed5276db26bdf4c85aa30fb1fadc479781d52d557145191f5f199f8cd76eb"

  depends_on "just" => :build
  depends_on :macos
  depends_on "python@3.14"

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
      (let* ((input (try (open "input.txt"))))
        (match (try (read-line (mut input) 4))
          ((some (var line)) (prin1 (list (greeting:answer) line)) (terpri))
          ((none) (error 'missing-line))))
    LISP

    assert_equal "(import greeting:main :as main)\n", shell_output("#{bin}/norn add greeting:main")
    assert_path_exists testpath/"norn.lock"
    (testpath/"norn.registry").unlink
    upstream.rename(testpath/"upstream-unavailable")
    (testpath/"input.txt").write "raw!\n"
    system bin/"nornc", "src/main.norn", "-o", "smoke"
    assert_equal %Q((42 "raw!")\n), shell_output("./smoke")

    (testpath/"worker").write <<~'SH'
      #!/bin/sh
      printf 'NORN-WORKER-1\n'
      while read -r state input; do
        printf '%s\n' "$((state + input))"
      done
    SH
    chmod 0755, testpath/"worker"
    (testpath/"src/worker-test.norn").write <<~LISP
      (declaim (ftype (function (string fixnum fixnum string) fixnum :fails io-error) request))
      (defun request (op id value path)
        (try (%worker-request (join-strings
                               (list op " " (integer-to-string id) " "
                                     (integer-to-string value) " " path)))))
      (let* ((worker (try (request "s" 0 40 "./worker"))))
        (try (request "t" worker 2 ""))
        (prin1 (try (request "v" worker 0 "")))
        (terpri)
        (try (request "q" worker 0 "")))
    LISP
    system bin/"nornc", "src/worker-test.norn", "-o", "worker-test"
    assert_equal "42\n", shell_output("./worker-test")
  end
end
