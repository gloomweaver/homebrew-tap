class Shsc < Formula
  desc "Fast Haskell compiler with a prompt, packages, formatter and language server"
  homepage "https://github.com/gloomweaver/shsc"
  license all_of: ["MIT", "BSD-3-Clause"]

  # `update.sh` changes the versions and checksums.
  if OS.mac?
    url "https://github.com/gloomweaver/shsc/releases/download/v0.2.2/shsc-0.2.2-macos-arm64.tar.gz"
    sha256 "32d672f034e20d34d4349c8e7ca59bb23860b9da03c4f0f7bbf9c4d365c76011"
  elsif Hardware::CPU.arm?
    url "https://github.com/gloomweaver/shsc/releases/download/v0.2.2/shsc-0.2.2-linux-arm64.tar.gz"
    sha256 "b76055f2a55834192cfccf381de2282bdbed5a7af36505a3f7e1a553398f7f1c"
  else
    url "https://github.com/gloomweaver/shsc/releases/download/v0.2.2/shsc-0.2.2-linux-x86_64.tar.gz"
    sha256 "55ecaf5782d44f60353d82d2bac7f7449247750bf3482085f68189b605c020b0"
  end

  livecheck do
    url :homepage
    strategy :github_latest
  end

  # clang compiles optimized builds and reads C headers. On macOS the one of the
  # Command Line Tools does, which Homebrew needs too.
  on_macos do
    depends_on arch: :arm64
    depends_on macos: :sequoia
  end

  on_linux do
    depends_on "llvm"
  end

  def install
    # The program finds its library next to itself, and is the prompt when it is
    # started as `shsci`.
    libexec.install "shsc", "shsci", "lib"
    if OS.mac?
      bin.install_symlink libexec/"shsc", libexec/"shsci"
    else
      clang = formula_opt_bin("llvm")/"clang"
      %w[shsc shsci].each do |name|
        (bin/name).write_env_script libexec/name, SHSC_CC: "${SHSC_CC:-#{clang}}"
      end
    end
    doc.install Dir["docs/*.md"]
  end

  test do
    ENV["SHSC_HOME"] = testpath/"home"
    ENV["XDG_CACHE_HOME"] = testpath/"cache"
    (testpath/"hello.hs").write <<~HASKELL
      import qualified Data.Map as M

      main :: IO ()
      main = print (M.toList (M.fromListWith (+) [(even n, n) | n <- [1 .. 10 :: Int]]))
    HASKELL
    want = "[(False,25),(True,30)]\n"
    assert_match version.to_s, shell_output("#{bin}/shsc --version")
    assert_equal want, shell_output("#{bin}/shsc run hello.hs")
    system bin/"shsc", "build", "-O", "hello.hs", "-o", "hello"
    assert_equal want, shell_output("./hello")
    assert_match "42", pipe_output(bin/"shsci", "6 * 7\n", 0)
  end
end
