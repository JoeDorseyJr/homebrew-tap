# typed: false
# frozen_string_literal: true

# Homebrew formula template for Magentical Server & mgtl CLI.
# On every v* release, .github/workflows/release.yml updates Formula/magentical-server.rb
# in JoeDorseyJr/homebrew-tap with the release version and SHA256 checksums.
class MagenticalServer < Formula
  desc "Daemon server and mgtl CLI for Magentical mobile AI coding control"
  homepage "https://github.com/JoeDorseyJr/magentical-releases"
  version "0.12.3"

  on_macos do
    url "https://github.com/JoeDorseyJr/magentical-releases/releases/download/v#{version}/magentical-server_#{version}_darwin_all.tar.gz"
    sha256 "d7e3885c825eb52514815204e95595ac33b2a6e92b5c9c34ec1e59fd6cf5d2f2"
  end

  on_linux do
    on_arm do
      url "https://github.com/JoeDorseyJr/magentical-releases/releases/download/v#{version}/magentical-server_#{version}_linux_arm64.tar.gz"
      sha256 "f2814633fba924f44b4c0ce03f36ca052e61e6c4a031c35825796893d85f0347"
    end

    on_intel do
      url "https://github.com/JoeDorseyJr/magentical-releases/releases/download/v#{version}/magentical-server_#{version}_linux_amd64.tar.gz"
      sha256 "37d5c8fbfe6888a129904bf0659cfe22ab26a859adf56279a5ca03a9e07fb467"
    end
  end

  def install
    bin.install "magentical-server"
    bin.install "mgtl"
    # Magentical.app holds the same server. `mgtl setup` runs it from there so macOS
    # lists the background item as "Magentical", not the signer's name.
    libexec.install "Magentical.app" if OS.mac?
  end

  # Keep `brew services` Linux-only. On macOS, Homebrew's generated plist cannot
  # set AssociatedBundleIdentifiers and points at the bare binary, which causes
  # System Settings > Login Items to list the code-signing developer's personal
  # name instead of "Magentical" (issue #142). macOS users run `mgtl setup`.
  on_linux do
    service do
      run [opt_bin/"magentical-server"]
      keep_alive true
      process_type :interactive
      working_dir Dir.home
      log_path var/"log/magentical-server.log"
      error_log_path var/"log/magentical-server.err.log"
      environment_variables PATH: "#{HOMEBREW_PREFIX}/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"
    end
  end

  def caveats
    <<~EOS
      To start Magentical Server as a background service at login:
        mgtl setup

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
