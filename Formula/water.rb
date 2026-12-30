class Water < Formula
  desc "Compiler for a small language where functions name what they may access"
  homepage "https://github.com/gloomweaver/water"

  # `update-water.sh` changes the versions and checksums.
  if OS.mac?
    url "https://github.com/gloomweaver/water/releases/download/v0.1.0/water-0.1.0-macos-arm64.tar.gz"
    sha256 "befa74034a185ef14659b34dc12a5ea62cddfadb8ae05107255ecc307ab2e7bd"
  elsif Hardware::CPU.arm?
    url "https://github.com/gloomweaver/water/releases/download/v0.1.0/water-0.1.0-linux-arm64.tar.gz"
    sha256 "a86abd8ad2b8795ae7e97a808dcbf85f2466c1a47de46bdf5f1a0326de6c9e68"
  else
    url "https://github.com/gloomweaver/water/releases/download/v0.1.0/water-0.1.0-linux-x86-64.tar.gz"
    sha256 "53ee8e1e5864dd4009eb9cd417b7f1bab9f9a96c0e39b37fc57114faabc201fb"
  end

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
    # The compiler finds its backend next to itself.
    libexec.install "water", "water-cranelift"
    bin.install_symlink libexec/"water"
    doc.install "SECURITY.md"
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
      fn main(io: cap Io):
        io.print("Hello, world!")
    WATER
    assert_match version.to_s, shell_output("#{bin}/water --version")
    assert_equal "Hello, world!\n", shell_output("#{bin}/water run hello.water")
    system bin/"water", "build", "--release", "hello.water", "-o", "hello"
    assert_equal "Hello, world!\n", shell_output("./hello")
  end
end
