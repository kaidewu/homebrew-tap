class Hippocampus < Formula
  desc "Local-first personal memory with semantic recall, an MCP server and a web UI"
  homepage "https://github.com/kaidewu/hippocampus#readme"
  version "1.2.1"
  if OS.mac? && Hardware::CPU.arm?
    url "https://github.com/kaidewu/hippocampus/releases/download/v1.2.1/hippocampus-aarch64-apple-darwin.tar.xz"
    sha256 "ec3c68a4bb04bb5ffdcf1f1f7b96b8ce4d33d640c172a04eb023362a594a92c2"
  end
  if OS.linux?
    if Hardware::CPU.arm?
      url "https://github.com/kaidewu/hippocampus/releases/download/v1.2.1/hippocampus-aarch64-unknown-linux-gnu.tar.xz"
      sha256 "1b9a2ebcb4ce05b498ea9ba7d3a0cad604f49c69ca1c1de4143ea099bf94b18a"
    end
    if Hardware::CPU.intel?
      url "https://github.com/kaidewu/hippocampus/releases/download/v1.2.1/hippocampus-x86_64-unknown-linux-gnu.tar.xz"
      sha256 "cdff72f54884b75a1a515bbe3ec9e400a9f3a268bd4e38635e0550122efa7b51"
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
