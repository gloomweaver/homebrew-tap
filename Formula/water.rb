class Water < Formula
  desc "Compiler for a small language where functions name what they may access"
  homepage "https://github.com/gloomweaver/water"

  # `update-water.sh` changes the versions and checksums.
  if OS.mac?
    url "https://github.com/gloomweaver/water/releases/download/v0.7.0/water-0.7.0-macos-arm64.tar.gz"
    sha256 "bb6213828f8bab9e0355e4b01a5f8572e222beaca1e60dd8cdb9442b4fcbc865"
  elsif Hardware::CPU.arm?
    url "https://github.com/gloomweaver/water/releases/download/v0.7.0/water-0.7.0-linux-arm64.tar.gz"
    sha256 "00cadc8b2b778859efc1ddbfb98d48496127f40d62b63b11f01ed81e9988a1cc"
  else
    url "https://github.com/gloomweaver/water/releases/download/v0.7.0/water-0.7.0-linux-x86-64.tar.gz"
    sha256 "723a153f569329737cbec8d41b9d222633f83ca6b9d9300afa757dd2f1696b22"
  end
  license all_of: ["MIT", "MIT-0"]

  livecheck do
    url :homepage
    strategy :github_latest
  end

  # The C compiler that links programs is the one of the Command Line Tools on macOS,
  # which Homebrew needs too, and the one of the system on Linux.
  on_macos do
    depends_on arch: :arm64
    depends_on macos: :sonoma
  end

  def install
    if OS.linux? && OS::Linux::Glibc.system_version < "2.39"
      odie "Water needs glibc 2.39 or later, such as in Ubuntu 24.04. This system has #{OS::Linux::Glibc.system_version}."
    end
    # The compiler finds its backend next to itself, and what programs with `eval` need.
    libexec.install "water", "water-cranelift", "libwater_eval.a", "libwater_jit.a"
    bin.install_symlink libexec/"water"
    doc.install "SECURITY.md", "licenses.txt"
  end

  def caveats
    on_linux do
      <<~EOS
        Water links programs with the C compiler of the system, `cc`:
          sudo apt install gcc
        `water build --release` makes faster programs if `clang` is installed too.
      EOS
    end
  end

  test do
    ENV["XDG_CACHE_HOME"] = testpath/"cache"
    (testpath/"hello.water").write <<~WATER
      fn main(io: cap Stdio):
        io.print("Hello, world!")
    WATER
    assert_match version.to_s, shell_output("#{bin}/water --version")
    assert_equal "Hello, world!\n", shell_output("#{bin}/water run hello.water")
    system bin/"water", "build", "--release", "hello.water", "-o", "hello"
    assert_equal "Hello, world!\n", shell_output("./hello")
  end
end
