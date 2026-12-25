class Hippocampus < Formula
  desc "Local-first personal memory with semantic recall, an MCP server and a web UI"
  homepage "https://github.com/kaidewu/hippocampus#readme"
  version "1.2.0"
  if OS.mac? && Hardware::CPU.arm?
    url "https://github.com/kaidewu/hippocampus/releases/download/v1.2.0/hippocampus-aarch64-apple-darwin.tar.xz"
    sha256 "ea7ce61d40ce0b3df7e9a64839808c2935e3874cf772094be11984a1a38bf19e"
  end
  if OS.linux?
    if Hardware::CPU.arm?
      url "https://github.com/kaidewu/hippocampus/releases/download/v1.2.0/hippocampus-aarch64-unknown-linux-gnu.tar.xz"
      sha256 "b2555293f6bc215ae782c80eadbf05b2bbd8f4f08e6d78bbaba2cb01c8c9455f"
    end
    if Hardware::CPU.intel?
      url "https://github.com/kaidewu/hippocampus/releases/download/v1.2.0/hippocampus-x86_64-unknown-linux-gnu.tar.xz"
      sha256 "488337c01cd245f73c2b2770e488a4dc6b1a677899d140a4aa7db71ac97c6f2f"
    end
  end
  license "MIT"

  BINARY_ALIASES = {
    "aarch64-apple-darwin":      {},
    "aarch64-unknown-linux-gnu": {},
    "x86_64-pc-windows-gnu":     {},
    "x86_64-unknown-linux-gnu":  {},
  }.freeze

  def target_triple
    cpu = Hardware::CPU.arm? ? "aarch64" : "x86_64"
    os = OS.mac? ? "apple-darwin" : "unknown-linux-gnu"

    "#{cpu}-#{os}"
  end

  def install_binary_aliases!
    BINARY_ALIASES[target_triple.to_sym].each do |source, dests|
      dests.each do |dest|
        bin.install_symlink bin/source.to_s => dest
      end
    end
  end

  def install
    if OS.mac? && Hardware::CPU.arm?
      bin.install "hippocampus"
    end
    if OS.linux? && Hardware::CPU.arm?
      bin.install "hippocampus"
    end
    if OS.linux? && Hardware::CPU.intel?
      bin.install "hippocampus"
    end

    install_binary_aliases!

    # Homebrew will automatically install these, so we don't need to do that
    doc_files = Dir["README.*", "readme.*", "LICENSE", "LICENSE.*", "CHANGELOG.*"]
    leftover_contents = Dir["*"] - doc_files

    # Install any leftover files in pkgshare; these are probably config or
    # sample files.
    pkgshare.install(*leftover_contents) unless leftover_contents.empty?
  end

  service do
    run [opt_bin/"hippocampus", "serve"]
    keep_alive successful_exit: false
    log_path var/"log/hippocampus.log"
    error_log_path var/"log/hippocampus.log"
  end
end
