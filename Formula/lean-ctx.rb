class LeanCtx < Formula
  desc "Local LeanCTX Context Gateway for AI systems"
  homepage "https://leanctx.com"
  version "3.12.24"
  # lean-ctx: Apache-2.0. Bundled LeanCTX Cockpit binary: LeanCTX Cockpit
  # EULA (LicenseRef-LeanCTX-Cockpit-EULA), which SPDX cannot express.
  license all_of: ["Apache-2.0", :cannot_represent]

  # Prebuilt bottles of the signed release binaries. Without them Homebrew
  # handles this formula as a source build and asks for current Command Line
  # Tools on macOS, although nothing is compiled.
  bottle do
    root_url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.24"
    sha256 cellar: :any_skip_relocation, arm64_monterey: "1eea870ef2ad01fd4a764085f777d3884fa24d483abd8c70ae98d8b9ade57735"
    sha256 cellar: :any_skip_relocation, monterey: "d9491633db4ace610afa5b54a5ff2daa2b8487dd2617e5b98786d9f76cfbd1e5"
    sha256 cellar: :any_skip_relocation, arm64_linux: "23052d56462a739c171752d73031d0176e9c55b278a0925bdb5a6948ba8694a6"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "73d31a0e1e46dc92da042021c04ce3b898c9c02a4b77a250c148b4ff284971a8"
  end

  # Semantic search (ctx_semantic_search / embeddings) loads
  # libonnxruntime at runtime; lean-ctx resolves it from the
  # Homebrew prefix lib dir. Without this dependency the dylib is
  # absent and ORT init fails. See issue #544.
  depends_on "onnxruntime"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.24/lean-ctx-aarch64-apple-darwin.tar.gz"
      sha256 "044acd9b1990368d9f891d7c4bd0b14c0f62be590ac47c4524c63302d5573446"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.24/lean-ctx-cockpit-aarch64-apple-darwin.tar.gz"
        sha256 "0ffcbb34ef1e1cc4edcdd04cbe5429d6b132c57693facb434463bb2bd1f0a97c"
      end
    else
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.24/lean-ctx-x86_64-apple-darwin.tar.gz"
      sha256 "d1be9e730e580efe03e16e3a7a2975abb16eb3c465f78e4f729a75c29280ae86"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.24/lean-ctx-cockpit-x86_64-apple-darwin.tar.gz"
        sha256 "31446012d887f5ac3aefb5ba29afe76fdf29ab1a94c2439f230bdb3b8e54e1b6"
      end
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.24/lean-ctx-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "aaf900d696003328ac24e8bbe55d508d3db36d3bece2f9bfbbd8241e87bcd8d0"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.24/lean-ctx-cockpit-aarch64-unknown-linux-gnu.tar.gz"
        sha256 "d3475668dd49af683e36872bf9d697375427260c73884e8cef2f7aadb166bf23"
      end
    else
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.24/lean-ctx-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "b4f5df0e4269b584398173c7aaa1004a59140979ff0f1586a67dd102ed8a24d3"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.24/lean-ctx-cockpit-x86_64-unknown-linux-gnu.tar.gz"
        sha256 "b87164f27cbf1c2321d3eb54d3d3a2fbbdcea1db7aca0d5fadf27838c026d720"
      end
    end
  end

  def install
    bin.install "lean-ctx"
    # The signed Cockpit bundle; lean-ctx verifies and imports it from
    # share/lean-ctx/cockpit on the first `lean-ctx cockpit`.
    resource("cockpit").stage do
      (share/"lean-ctx/cockpit").install "channel.json", "channel.sig",
                                         "archive.tar.gz", "manifest.json", "manifest.sig"
    end
  end

  def caveats
    <<~TEXT
      lean-ctx is licensed under Apache-2.0.
      The bundled LeanCTX Cockpit (lean-ctx cockpit) is free to use, including
      commercially, under the LeanCTX Cockpit EULA; it is not open source.
    TEXT
  end

  test do
    assert_match "lean-ctx 3.12.24", shell_output("#{bin}/lean-ctx --version")
    assert_path_exists share/"lean-ctx/cockpit/manifest.json"
  end
end
