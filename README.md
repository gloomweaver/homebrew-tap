# homebrew-tap

Homebrew formulae by gloomweaver.

| Formula | |
| --- | --- |
| `shsc` | [Slop Haskell Compiler](https://github.com/gloomweaver/shsc): the compiler, its prompt `shsci`, packages, formatter, linter and language server |

## Install

Homebrew only loads formulae of taps you trust, so tell it once:

```bash
brew tap gloomweaver/tap && brew trust gloomweaver/tap
```

```bash
brew install shsc
```

shsc runs on Linux for now, and is tested on ARM64 only. Homebrew refuses to install it on macOS, because shsc
cannot make macOS programs yet. It is built from source, which takes about two
minutes, and needs a C compiler and the C headers of the system at run time.
Homebrew also installs LLVM, whose clang makes the optimized builds (`shsc build -O`).
To use another clang, 20 or later, set `SHSC_CC` to its path.

Update with:

```bash
brew update && brew upgrade shsc
```

## VS Code

Download `shsc.vsix` from the [latest release](https://github.com/gloomweaver/shsc/releases/latest), then:

```bash
code --install-extension shsc.vsix
```

It starts the language server of the installed `shsc`.

## New versions

For now by hand. The steps for a release of shsc, with the extension and this tap, are
in [docs/release.md](https://github.com/gloomweaver/shsc/blob/main/docs/release.md).
The one for the tap writes a tag and its commit into `Formula/shsc.rb`:

```bash
brew bump-formula-pr --write-only --commit --tag=v0.2.0 --revision=COMMIT gloomweaver/tap/shsc
```
