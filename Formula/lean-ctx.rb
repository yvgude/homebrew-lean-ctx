class LeanCtx < Formula
  desc "Local LeanCTX Context Gateway for AI systems"
  homepage "https://leanctx.com"
  version "3.12.11"
  # lean-ctx: Apache-2.0. Bundled LeanCTX Cockpit binary: LeanCTX Cockpit
  # EULA (LicenseRef-LeanCTX-Cockpit-EULA), which SPDX cannot express.
  license all_of: ["Apache-2.0", :cannot_represent]

  # Prebuilt bottles of the signed release binaries. Without them Homebrew
  # handles this formula as a source build and asks for current Command Line
  # Tools on macOS, although nothing is compiled.
  bottle do
    root_url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.11"
    sha256 cellar: :any_skip_relocation, arm64_monterey: "7895592631902d3049447b680c9bf69b69bdd29167de8c4fb8dcafc8bd9a0d82"
    sha256 cellar: :any_skip_relocation, monterey: "c26b27a5dd061cc7da22387baf9501df3221d2d37841ce9edc1662151dab6723"
    sha256 cellar: :any_skip_relocation, arm64_linux: "5e7492869ff081e60ce1f26b414babebf30f906a519d1433127776a2b9e3f0d8"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "acd8190e591f3ac4cd69c3aca4a78afa4457599cd8aa6b43d7526dfb37e52b52"
  end

  # Semantic search (ctx_semantic_search / embeddings) loads
  # libonnxruntime at runtime; lean-ctx resolves it from the
  # Homebrew prefix lib dir. Without this dependency the dylib is
  # absent and ORT init fails. See issue #544.
  depends_on "onnxruntime"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.11/lean-ctx-aarch64-apple-darwin.tar.gz"
      sha256 "6fd6ba95497ccaf7caf830e60e84462f4ea60768f6602e129356f1bbbc4907e0"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.11/lean-ctx-cockpit-aarch64-apple-darwin.tar.gz"
        sha256 "032e72c8c452bc5d2e37cba9eca06a3d7ce57f5f01c0e9d2890561dcac954410"
      end
    else
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.11/lean-ctx-x86_64-apple-darwin.tar.gz"
      sha256 "55c2ff121afd31e5f568fe7ac3ead6c7491f01df17b70317d26f49f0c14dc909"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.11/lean-ctx-cockpit-x86_64-apple-darwin.tar.gz"
        sha256 "d0d2dc974d9aa5d1991c0d93ee0a3953db47f54bc4e96c198d66541245d312e9"
      end
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.11/lean-ctx-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "3a4e8097b888dfbb3d8d0337084cb2059c82a0770d116ba13e2a0939f6029ad2"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.11/lean-ctx-cockpit-aarch64-unknown-linux-gnu.tar.gz"
        sha256 "53d3147dd606e68983d2dde5c5119028c35e64e5b0bbb1a636a9fae8685dd27e"
      end
    else
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.11/lean-ctx-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "631a7294736f5273e69a982d1ef49116d72e8d06cfe19e230b123c280ba9d8ca"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.11/lean-ctx-cockpit-x86_64-unknown-linux-gnu.tar.gz"
        sha256 "7184e146b86fb6f332e4f5bbf72c3ae205b84d80f8ed6e54b19ec1b17189a85b"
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
    assert_match "lean-ctx 3.12.11", shell_output("#{bin}/lean-ctx --version")
    assert_path_exists share/"lean-ctx/cockpit/manifest.json"
  end
end
