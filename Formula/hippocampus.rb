class Hippocampus < Formula
  desc "Local-first personal memory with semantic recall, an MCP server and a web UI"
  homepage "https://github.com/kaidewu/hippocampus#readme"
  version "1.4.0"
  if OS.mac? && Hardware::CPU.arm?
    url "https://github.com/kaidewu/hippocampus/releases/download/v1.4.0/hippocampus-aarch64-apple-darwin.tar.xz"
    sha256 "df633247322c7a043a2ba295c5c4a50ebbddf1733bcbd63e483fdfeb1f8557e1"
  end
  if OS.linux?
    if Hardware::CPU.arm?
      url "https://github.com/kaidewu/hippocampus/releases/download/v1.4.0/hippocampus-aarch64-unknown-linux-gnu.tar.xz"
      sha256 "b0de280c46f630e66e6fc93abcdb4de47cd397571eae83a30eda9c6bfa3d2622"
    end
    if Hardware::CPU.intel?
      url "https://github.com/kaidewu/hippocampus/releases/download/v1.4.0/hippocampus-x86_64-unknown-linux-gnu.tar.xz"
      sha256 "3152eca22442f88858e179266d3d0ad530330dc7998f9180d1be8a2fba08bf1e"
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
