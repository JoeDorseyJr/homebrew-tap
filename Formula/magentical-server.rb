# typed: false
# frozen_string_literal: true

# Homebrew formula template for Magentical Server & mgtl CLI.
# On every v* release, .github/workflows/release.yml updates Formula/magentical-server.rb
# in JoeDorseyJr/homebrew-tap with the release version and SHA256 checksums.
class MagenticalServer < Formula
  desc "Daemon server and mgtl CLI for Magentical mobile AI coding control"
  homepage "https://github.com/JoeDorseyJr/magentical-releases"
  version "0.12.0"

  on_macos do
    url "https://github.com/JoeDorseyJr/magentical-releases/releases/download/v#{version}/magentical-server_#{version}_darwin_all.tar.gz"
    sha256 "42acc6baf213cba9d292bd8480c7289279899e9dd1b1eecf772c1d222466ba71"
  end

  on_linux do
    on_arm do
      url "https://github.com/JoeDorseyJr/magentical-releases/releases/download/v#{version}/magentical-server_#{version}_linux_arm64.tar.gz"
      sha256 "e89b11833f24c18dfed3433d7053608cc08c8081f0e4b4a5e3dff0bca68e9cc8"
    end

    on_intel do
      url "https://github.com/JoeDorseyJr/magentical-releases/releases/download/v#{version}/magentical-server_#{version}_linux_amd64.tar.gz"
      sha256 "947c0a2796f37e0f6339cfe80429d29631bb5fcb0c41fc266f83fb7249350a31"
    end
  end

  def install
    bin.install "magentical-server"
    bin.install "mgtl"
  end

  service do
    run [opt_bin/"magentical-server"]
    keep_alive true
    process_type :interactive
    working_dir Dir.home
    log_path var/"log/magentical-server.log"
    error_log_path var/"log/magentical-server.err.log"
    environment_variables PATH: "#{HOMEBREW_PREFIX}/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"
  end

  def caveats
    <<~EOS
      To start Magentical Server as a background service:
        brew services start magentical-server

      Or run it in the foreground:
        magentical-server

      Then pair your phone:
        mgtl pair
    EOS
  end

  test do
    assert_match "mgtl version:", shell_output("#{bin}/mgtl version")
  end
end
