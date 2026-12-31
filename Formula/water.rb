class Water < Formula
  desc "Compiler for a small language where functions name what they may access"
  homepage "https://github.com/gloomweaver/water"

  # `update-water.sh` changes the versions and checksums.
  if OS.mac?
    url "https://github.com/gloomweaver/water/releases/download/v0.5.0/water-0.5.0-macos-arm64.tar.gz"
    sha256 "581a42e8a899eff1015d0278265270e447b137328a2c5c6e6ecde98643d007d8"
  elsif Hardware::CPU.arm?
    url "https://github.com/gloomweaver/water/releases/download/v0.5.0/water-0.5.0-linux-arm64.tar.gz"
    sha256 "8ea0b5624a690c0637f4efe27924b4bd8b101e1ce93c88f63aaac4bb9aeef5aa"
  else
    url "https://github.com/gloomweaver/water/releases/download/v0.5.0/water-0.5.0-linux-x86-64.tar.gz"
    sha256 "e803009aeba75cc421e171c96fd80d4cb1ca795393d8fcf23c3446adb925ea19"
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
