class Lilbee < Formula
  desc "Whole local AI stack in one binary: models, cited search, crawler"
  homepage "https://github.com/tobocop2/lilbee"
  version "0.6.90b694"
  license "MIT"

  # The main Mac builds need macOS 15. Below that, each arch takes its compat
  # build. The renderer drops a compat block when the release has no such asset.
  on_macos do
    on_arm do
      url "https://github.com/tobocop2/lilbee/releases/download/v#{version}/lilbee-macos-arm64"
      sha256 "55888cf6e2158399c92e0d4469b3fd00fdd17dc726fa0f55ad94230ae34ea88d"
    end

    on_intel do
      url "https://github.com/tobocop2/lilbee/releases/download/v#{version}/lilbee-macos-x86_64"
      sha256 "111e98dc093e30ad641872e6840873766ad1d943dffea1021a1691c62e2b846d"

      on_sonoma :or_older do
        url "https://github.com/tobocop2/lilbee/releases/download/v#{version}/lilbee-compat-macos-x86_64"
        sha256 "d90c0ad23eb9a89dd21801e24ff670d808cb06339c17e346279381c00cc8139e"
      end
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/tobocop2/lilbee/releases/download/v#{version}/lilbee-linux-x86_64"
      sha256 "0b8272b6696b8f6c9e25a2bb5418943d32c2038884d603390b23217fb5bd3646"
    end
  end

  # The first macOS release each Mac asset loads on, from .github/release-cells.yml
  # and .github/oldmac-cells.yml. The macOS blocks above match whole releases, so
  # the install checks the floor of the asset it got.
  MACOS_FLOORS = {
    "lilbee-macos-arm64"         => "15.0",
    "lilbee-macos-x86_64"        => "15.0",
    "lilbee-compat-macos-arm64"  => "12.3",
    "lilbee-compat-macos-x86_64" => "12.0",
  }.freeze

  def install
    binary = Dir["lilbee-*"].first
    floor = MACOS_FLOORS[binary]
    if OS.mac? && floor && MacOS.full_version < floor
      odie "lilbee needs macOS #{floor} or newer. This Mac runs #{MacOS.full_version}."
    end

    bin.install binary => "lilbee"

    # The binary is unsigned (Apple charges $99/yr for signing). Clear the
    # com.apple.quarantine xattr Homebrew applied during download so Gatekeeper
    # does not block first launch. Mirrors what the Obsidian plugin does at runtime.
    system "xattr", "-cr", bin/"lilbee" if OS.mac?
  end

  service do
    run [opt_bin/"lilbee", "serve", "--host", "127.0.0.1", "--port", "42697"]
    keep_alive true
    log_path var/"log/lilbee/serve.log"
    error_log_path var/"log/lilbee/serve.err.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/lilbee --version")
  end
end
