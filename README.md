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

## Modules preview

The optional preview builds a pinned development snapshot and installs both
`norn` and `nornc` in its own Homebrew keg.

```sh
brew tap lesliesrussell/norn
brew trust --formula lesliesrussell/norn/norn-preview
brew install lesliesrussell/norn/norn-preview
export PATH="$(brew --prefix lesliesrussell/norn/norn-preview)/bin:$PATH"
norn add --help
```

The PATH change selects the preview for the current shell. Use the
[modules and package guide](https://github.com/lesliesrussell/norn/blob/cbd8cfd8586a0074e15c189700fa3b6d5fa39800/MODULES-DESIGN.md)
to create a project and configure its registry.
