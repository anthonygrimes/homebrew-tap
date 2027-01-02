class Paddock < Formula
  desc "Run projects in Lima VMs, away from the host"
  homepage "https://anthonygrimes.github.io/paddock/"
  url "https://github.com/anthonygrimes/paddock/releases/download/2027.1.1/paddock-2027.1.1-darwin-arm64.tar.gz"
  sha256 "d97873ef6ab01bdc64b1b359ea18eb46e6628bc11bf9dd65dbf3196fbaafaf68"
  license "MIT"

  depends_on arch: :arm64
  depends_on "git"
  depends_on "lima"
  depends_on macos: :ventura

  def install
    bin.install "paddock"
    generate_completions_from_executable(bin/"paddock", shell_parameter_format: :cobra)
  end

  test do
    assert_match "\"version\":\"#{version}\"", shell_output("#{bin}/paddock version --json")
  end
end
