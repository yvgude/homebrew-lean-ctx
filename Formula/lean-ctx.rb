class LeanCtx < Formula
  desc "Local LeanCTX Context Gateway for AI systems"
  homepage "https://leanctx.com"
  version "3.12.31"
  # lean-ctx: Apache-2.0. Bundled LeanCTX Cockpit binary: LeanCTX Cockpit
  # EULA (LicenseRef-LeanCTX-Cockpit-EULA), which SPDX cannot express.
  license all_of: ["Apache-2.0", :cannot_represent]

  # Prebuilt bottles of the signed release binaries. Without them Homebrew
  # handles this formula as a source build and asks for current Command Line
  # Tools on macOS, although nothing is compiled.
  bottle do
    root_url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.31"
    sha256 cellar: :any_skip_relocation, arm64_monterey: "7a492c73fc9406d8fe18c452b031552e403aa09ba20949b20d40cb9410c63c0c"
    sha256 cellar: :any_skip_relocation, monterey: "ddced1bdea2a1953b6821d3399157db9d2e0aed4aad26215791c43f0643e93c3"
    sha256 cellar: :any_skip_relocation, arm64_linux: "d9ed9d8018104cec98ea7bd15f186727ae54238ed67b866fd9139b6738d9861d"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "7a3ba93471fd18d2740dc6ddce93b84418529e75e5975b8eca32404aa2f4acb3"
  end

  # Semantic search (ctx_semantic_search / embeddings) loads
  # libonnxruntime at runtime; lean-ctx resolves it from the
  # Homebrew prefix lib dir. Without this dependency the dylib is
  # absent and ORT init fails. See issue #544.
  depends_on "onnxruntime"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.31/lean-ctx-aarch64-apple-darwin.tar.gz"
      sha256 "e3b4b1c940e8c336ec7c406b61eba65b242681ddf4f7054a6d265e2ce94ddf59"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.31/lean-ctx-cockpit-aarch64-apple-darwin.tar.gz"
        sha256 "21eb310e255c74ad008314d6df1506a1f05540680b52656b628440b02fd3edd3"
      end
    else
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.31/lean-ctx-x86_64-apple-darwin.tar.gz"
      sha256 "aa9e99e549a23a13026f0dc18dd4c421497a2e1fb84338d6d23e7e4717f4ee6b"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.31/lean-ctx-cockpit-x86_64-apple-darwin.tar.gz"
        sha256 "574939538c70347987093ca1b72845651095a0faa4850a49f847aebc15512f6e"
      end
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.31/lean-ctx-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "e96df47bccef367c34b32a591ba579110c6dd3124f3944c05c38d860737f3fc6"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.31/lean-ctx-cockpit-aarch64-unknown-linux-gnu.tar.gz"
        sha256 "b5a39fb500b8b67dc366402400683488814bfcba28f1b3d73f7699cbe2844b35"
      end
    else
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.31/lean-ctx-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "11c252f6bb5dfe8d36f12c4bf1b38e39f03d7a0cbf81c6bb8f48d42b413135d3"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.31/lean-ctx-cockpit-x86_64-unknown-linux-gnu.tar.gz"
        sha256 "0a52865f8e443db1b6012a1ef28fb56155fe7c6fcae1143640ed3bbf4ccdf1b1"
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
    assert_match "lean-ctx 3.12.31", shell_output("#{bin}/lean-ctx --version")
    assert_path_exists share/"lean-ctx/cockpit/manifest.json"
  end
end
