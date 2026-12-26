class Paddock < Formula
  desc "Run projects in Lima VMs, away from the host"
  homepage "https://anthonygrimes.github.io/paddock/"
  url "https://github.com/anthonygrimes/paddock/archive/refs/tags/2026.12.2.tar.gz"
  sha256 "be6edc0f3e68607342e6cd595870471111bfa4fd0670daf0418980e3f1e7657d"
  license "MIT"

  depends_on "go" => :build
  depends_on arch: :arm64
  depends_on "git"
  depends_on "lima"
  depends_on macos: :ventura

  def install
    ldflags = "-X github.com/anthonygrimes/paddock/internal/buildinfo.version=#{version}"
    system "go", "build", *std_go_args(ldflags:)
    generate_completions_from_executable(bin/"paddock", shell_parameter_format: :cobra)
  end

  test do
    assert_match "\"version\":\"#{version}\"", shell_output("#{bin}/paddock version --json")
  end
end
