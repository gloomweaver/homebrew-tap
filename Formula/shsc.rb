class Shsc < Formula
  desc "Fast Haskell compiler with a prompt, packages, formatter and language server"
  homepage "https://github.com/gloomweaver/shsc"
  license all_of: ["MIT", "BSD-3-Clause"]

  # `update.sh` changes the versions and checksums.
  if OS.mac?
    url "https://github.com/gloomweaver/shsc/releases/download/v0.2.7/shsc-0.2.7-macos-arm64.tar.gz"
    sha256 "544985f0662e116e5de62fd0b55a270d58579cdef468ef69f7823406ef70565a"
  elsif Hardware::CPU.arm?
    url "https://github.com/gloomweaver/shsc/releases/download/v0.2.7/shsc-0.2.7-linux-arm64.tar.gz"
    sha256 "6ebde7acebc05b90dd437890e5c4f1b36a486bb498cab04d8a24f253345f3966"
  else
    url "https://github.com/gloomweaver/shsc/releases/download/v0.2.7/shsc-0.2.7-linux-x86_64.tar.gz"
    sha256 "e36c6ec624d41988bf164da0ef4ada85e8202b7f3e61cd72ee1d74a357a3b6a8"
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
    pkgshare.install "nvim"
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
