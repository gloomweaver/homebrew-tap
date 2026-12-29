class Shsc < Formula
  desc "Fast Haskell compiler with a prompt, packages, formatter and language server"
  homepage "https://github.com/gloomweaver/shsc"
  license all_of: ["MIT", "BSD-3-Clause"]

  # `update.sh` changes the versions and checksums.
  if Hardware::CPU.arm?
    url "https://github.com/gloomweaver/shsc/releases/download/v0.1.0/shsc-0.1.0-linux-arm64.tar.gz"
    sha256 "8a43bc21bac42a2024dc7dba6a1946696161526eaff338853aec94408817e826"
  else
    url "https://github.com/gloomweaver/shsc/releases/download/v0.1.0/shsc-0.1.0-linux-x86_64.tar.gz"
    sha256 "b7b2aeee48890c73ae6683c82d75331c0b789b0df4635e727fb4e56e5b897af4"
  end

  livecheck do
    url :homepage
    strategy :github_latest
  end

  depends_on :linux # macOS comes with the next version
  # clang 20 or later compiles optimized builds and reads C headers.
  depends_on "llvm"

  def install
    # The program finds its library next to itself, and is the prompt when it is
    # started as `shsci`.
    libexec.install "shsc", "shsci", "lib"
    clang = formula_opt_bin("llvm")/"clang"
    %w[shsc shsci].each do |name|
      (bin/name).write_env_script libexec/name, SHSC_CC: "${SHSC_CC:-#{clang}}"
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
