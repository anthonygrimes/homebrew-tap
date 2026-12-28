class Paddock < Formula
  desc "Run projects in Lima VMs, away from the host"
  homepage "https://anthonygrimes.github.io/paddock/"
  url "https://github.com/anthonygrimes/paddock/releases/download/2026.12.3/paddock-2026.12.3-darwin-arm64.tar.gz"
  sha256 "2b93704fe267b46b44079f0a17a731f7fb155d465411b291791b7469b1a1bc5c"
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
