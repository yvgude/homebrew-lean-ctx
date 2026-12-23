class LeanCtx < Formula
  desc "Local LeanCTX Context Gateway for AI systems"
  homepage "https://leanctx.com"
  version "3.12.27"
  # lean-ctx: Apache-2.0. Bundled LeanCTX Cockpit binary: LeanCTX Cockpit
  # EULA (LicenseRef-LeanCTX-Cockpit-EULA), which SPDX cannot express.
  license all_of: ["Apache-2.0", :cannot_represent]

  # Prebuilt bottles of the signed release binaries. Without them Homebrew
  # handles this formula as a source build and asks for current Command Line
  # Tools on macOS, although nothing is compiled.
  bottle do
    root_url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.27"
    sha256 cellar: :any_skip_relocation, arm64_monterey: "49f1696ccd601e65bfb4a31d94cf8a3618fcbf757784f47e689891ea08f8e83a"
    sha256 cellar: :any_skip_relocation, monterey: "3d52958b1f38c84f3c2b439162225a297710144b69b898ec4d35790303ec5fe1"
    sha256 cellar: :any_skip_relocation, arm64_linux: "51ed27422c58d514fab89733e607e80fde769c9ce8b778800ce7dd0852b7b7d6"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "4fee7cf0ab209d580b886d5ee8e786055b031b4bc00a6fb0d2ca6a2785dcc5d3"
  end

  # Semantic search (ctx_semantic_search / embeddings) loads
  # libonnxruntime at runtime; lean-ctx resolves it from the
  # Homebrew prefix lib dir. Without this dependency the dylib is
  # absent and ORT init fails. See issue #544.
  depends_on "onnxruntime"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.27/lean-ctx-aarch64-apple-darwin.tar.gz"
      sha256 "800c4650b2942e8ca4b66abf353a228e5805121deb5b1d776d55c35dece561a9"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.27/lean-ctx-cockpit-aarch64-apple-darwin.tar.gz"
        sha256 "b9a6916d66ee4e53cacc20e12d2cd6319de945c1871cb2ebf22742007ca6b962"
      end
    else
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.27/lean-ctx-x86_64-apple-darwin.tar.gz"
      sha256 "83d952356cb580a42f5e46d4653952f303f909b098d441528188383083b403a2"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.27/lean-ctx-cockpit-x86_64-apple-darwin.tar.gz"
        sha256 "1badb0b40c08310497d4daa9de1e93c3acb00731c3fb71693508424f91365a4a"
      end
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.27/lean-ctx-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "195663eb417a9e6b712427168f9183abf49a8543903ff2d9824c34f199368783"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.27/lean-ctx-cockpit-aarch64-unknown-linux-gnu.tar.gz"
        sha256 "86f96a903dffeb913a2cebd44aeaa5d7494c5f37726e455341948666303d2bbd"
      end
    else
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.27/lean-ctx-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "1ebbba8017026db9a4e0f2b25cc8e6323001fc75bb9c4e509ec48f77d9136b7f"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.27/lean-ctx-cockpit-x86_64-unknown-linux-gnu.tar.gz"
        sha256 "90a90a4ae72a110b84d2aedf50a3eeca9582eed63b0bd2bf380cb0e965946b6c"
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
    assert_match "lean-ctx 3.12.27", shell_output("#{bin}/lean-ctx --version")
    assert_path_exists share/"lean-ctx/cockpit/manifest.json"
  end
end
