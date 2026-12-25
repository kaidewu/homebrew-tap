class Hippocampus < Formula
  desc "Local-first personal memory with semantic recall, an MCP server and a web UI"
  homepage "https://github.com/kaidewu/hippocampus#readme"
  version "1.3.0"
  if OS.mac? && Hardware::CPU.arm?
    url "https://github.com/kaidewu/hippocampus/releases/download/v1.3.0/hippocampus-aarch64-apple-darwin.tar.xz"
    sha256 "6cbe3675f3cd67c8a0baa604af3042d5b3aabbaae8a5df6683b02bd924f0aa51"
  end
  if OS.linux?
    if Hardware::CPU.arm?
      url "https://github.com/kaidewu/hippocampus/releases/download/v1.3.0/hippocampus-aarch64-unknown-linux-gnu.tar.xz"
      sha256 "1150870457eefa2cbe892831b4f8ffb2f8bf75e69121fbfbd4beba03c4a4c4cb"
    end
    if Hardware::CPU.intel?
      url "https://github.com/kaidewu/hippocampus/releases/download/v1.3.0/hippocampus-x86_64-unknown-linux-gnu.tar.xz"
      sha256 "f388edda28066e838f869fc47af8904fd834d76aa0b2e85579c63a59cc1cd978"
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
