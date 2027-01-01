class Water < Formula
  desc "Compiler for a small language where functions name what they may access"
  homepage "https://github.com/gloomweaver/water"

  # `update-water.sh` changes the versions and checksums.
  if OS.mac?
    url "https://github.com/gloomweaver/water/releases/download/v0.7.1/water-0.7.1-macos-arm64.tar.gz"
    sha256 "815464cb38551f600d768f0b8734ad1749e8ef388d67503f9b512884e84cb104"
  elsif Hardware::CPU.arm?
    url "https://github.com/gloomweaver/water/releases/download/v0.7.1/water-0.7.1-linux-arm64.tar.gz"
    sha256 "f339501f000b7214a7f46d98b2fafa08b83e718fcc56cfc701f781d23fc0a4d2"
  else
    url "https://github.com/gloomweaver/water/releases/download/v0.7.1/water-0.7.1-linux-x86-64.tar.gz"
    sha256 "b817c2e14081cb7de9a523b0728046f14d18e556a791fa1a27eb2917fb395463"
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
