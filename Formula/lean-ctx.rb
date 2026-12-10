class LeanCtx < Formula
  desc "Local LeanCTX Context Gateway for AI systems"
  homepage "https://leanctx.com"
  version "3.12.17"
  # lean-ctx: Apache-2.0. Bundled LeanCTX Cockpit binary: LeanCTX Cockpit
  # EULA (LicenseRef-LeanCTX-Cockpit-EULA), which SPDX cannot express.
  license all_of: ["Apache-2.0", :cannot_represent]

  # Prebuilt bottles of the signed release binaries. Without them Homebrew
  # handles this formula as a source build and asks for current Command Line
  # Tools on macOS, although nothing is compiled.
  bottle do
    root_url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.17"
    sha256 cellar: :any_skip_relocation, arm64_monterey: "58f3f77341fb31aa0dbcd2dfdaf3eded3a4f8e82daebe730bafedfd2ec710b71"
    sha256 cellar: :any_skip_relocation, monterey: "5031f9ada83ec122c25316f148f78d5864905e882706d88d80fa401a466f13cf"
    sha256 cellar: :any_skip_relocation, arm64_linux: "6213abcefd7725117748c0fab13a9036196f268089aca986bd2959d6c01e18fd"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "0fc4a8080ad515d866eaa01123e4452d90480bb55dd8538d7f68726ed23e5865"
  end

  # Semantic search (ctx_semantic_search / embeddings) loads
  # libonnxruntime at runtime; lean-ctx resolves it from the
  # Homebrew prefix lib dir. Without this dependency the dylib is
  # absent and ORT init fails. See issue #544.
  depends_on "onnxruntime"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.17/lean-ctx-aarch64-apple-darwin.tar.gz"
      sha256 "af19afd1d86c1bde3dbfcc0387efbd4f518eec5dfe9fff2dc13d282dba91bdcf"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.17/lean-ctx-cockpit-aarch64-apple-darwin.tar.gz"
        sha256 "eef7e8ccf27b0f7d51857458fbe6773b82d3668e2d0e59b339ebb37edd3f4f0f"
      end
    else
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.17/lean-ctx-x86_64-apple-darwin.tar.gz"
      sha256 "a0dd6ae7447a5ad65e236d471ad70787bc691d73ce355dfdd2f7c12d3cae41d2"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.17/lean-ctx-cockpit-x86_64-apple-darwin.tar.gz"
        sha256 "98214e7a2a44ee68b7577a1c1901feb676ae9c34b9434f42fd994570b9e9f44c"
      end
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.17/lean-ctx-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "78883a2e427c0c1a2480cb27da8a78c6de6f902dd78b2ee6acf599e0925932af"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.17/lean-ctx-cockpit-aarch64-unknown-linux-gnu.tar.gz"
        sha256 "49eb03c995e3ad3ab4af93ddf045196d15927ca51baed0605bc0d5602f347a6a"
      end
    else
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.17/lean-ctx-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "a1baa2909ca9bedb052aca0e225efea7025166aec39d794be42ecccb60f7e9ec"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.17/lean-ctx-cockpit-x86_64-unknown-linux-gnu.tar.gz"
        sha256 "a2b4c8ee7a86bd264efc6dcb1737d2fda9bf65180a0546a02a0a716c5c047e26"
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
    assert_match "lean-ctx 3.12.17", shell_output("#{bin}/lean-ctx --version")
    assert_path_exists share/"lean-ctx/cockpit/manifest.json"
  end
end
