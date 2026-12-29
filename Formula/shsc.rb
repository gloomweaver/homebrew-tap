class Shsc < Formula
  desc "Fast Haskell compiler with a prompt, packages, formatter and language server"
  homepage "https://github.com/gloomweaver/shsc"
  url "https://github.com/gloomweaver/shsc.git",
      tag:      "v0.1.0",
      revision: "5f2e66d4b1de05c4daee3afa1f9a4a0cc9bdf389"
  license all_of: ["MIT", "BSD-3-Clause"]
  head "https://github.com/gloomweaver/shsc.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  depends_on "rust" => :build
  depends_on :linux # shsc does not make programs for macOS yet
  # clang 20 or later compiles optimized builds and reads C headers.
  depends_on "llvm"

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/shsc", root: buildpath/"out")

    # The program finds its library next to itself, and is the prompt when it is
    # started as `shsci`.
    libexec.install "out/bin/shsc", "lib"
    libexec.install_symlink "shsc" => "shsci"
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
    assert_match build.head? ? "shsc" : version.to_s, shell_output("#{bin}/shsc --version")
    assert_equal want, shell_output("#{bin}/shsc run hello.hs")
    system bin/"shsc", "build", "-O", "hello.hs", "-o", "hello"
    assert_equal want, shell_output("./hello")
    assert_match "42", pipe_output(bin/"shsci", "6 * 7\n", 0)
  end
end
