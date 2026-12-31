# Homebrew tap for Norn

Install the [Norn toolchain](https://lesliesrussell.github.io/norn/) on macOS
with the Xcode Command Line Tools.

```sh
brew tap lesliesrussell/norn
brew trust --formula lesliesrussell/norn/norn
brew install lesliesrussell/norn/norn
nornc --version
norn add --help
```

The trust command applies on Homebrew versions that require explicit trust
for third-party formulae. The formula currently builds a pinned development
snapshot and links both commands into Homebrew's bin directory. The matching
runtime lives alongside the compiler in the formula's private libexec.

```sh
printf '(prin1 (+ 20 22))\n(terpri)\n' > hello.norn
nornc hello.norn -o hello
./hello
```

The snapshot supports modules, offline packages, bounded line input, and the
process runtime used by [Norn Workers](https://github.com/lesliesrussell/norn-workers).
See the [modules and package guide](https://github.com/lesliesrussell/norn/blob/master/MODULES-DESIGN.md).

## Upgrade

```sh
brew update
brew upgrade lesliesrussell/norn/norn
```

The old `norn-preview` name maps to `norn`. If Homebrew reports that the
old package needs migration, use the migration command before upgrading.

```sh
brew migrate norn-preview
brew upgrade lesliesrussell/norn/norn
```

After verifying the upgrade, `brew cleanup norn` removes superseded kegs.
Remove any shell PATH entry you added for `opt/norn-preview/bin`. The formula
links both commands into the usual Homebrew bin directory.
