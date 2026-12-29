# Homebrew tap for Norn

Install the [Norn compiler](https://lesliesrussell.github.io/norn/) on macOS.
The build uses the Xcode Command Line Tools.

```sh
brew tap lesliesrussell/norn
brew trust --formula lesliesrussell/norn/norn
brew install lesliesrussell/norn/norn
nornc --version
```

Use the trust command on Homebrew versions that require explicit trust for third-party formulae.

```sh
printf '(prin1 (+ 20 22))\n(terpri)\n' > hello.norn
nornc hello.norn -o hello
./hello
```

Homebrew links `nornc` into its `bin` directory. The corresponding runtime
object lives alongside the compiler under the formula's private `libexec`.
