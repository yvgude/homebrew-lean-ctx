class LeanCtx < Formula
  desc "Local LeanCTX Context Gateway for AI systems"
  homepage "https://leanctx.com"
  version "3.12.26"
  # lean-ctx: Apache-2.0. Bundled LeanCTX Cockpit binary: LeanCTX Cockpit
  # EULA (LicenseRef-LeanCTX-Cockpit-EULA), which SPDX cannot express.
  license all_of: ["Apache-2.0", :cannot_represent]

  # Prebuilt bottles of the signed release binaries. Without them Homebrew
  # handles this formula as a source build and asks for current Command Line
  # Tools on macOS, although nothing is compiled.
  bottle do
    root_url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.26"
    sha256 cellar: :any_skip_relocation, arm64_monterey: "961e45cb9120bf47af8ea10957bfc5b8cddbd0bab3afd3f84df1798c0c16ef79"
    sha256 cellar: :any_skip_relocation, monterey: "412ddfc92d326820b49a176a7a90c7712c43c49f2f5c7886cfb12889a7f5af26"
    sha256 cellar: :any_skip_relocation, arm64_linux: "02f408cf87da26c98cf7bafa36368103a2ae8f3045b7486fb4ee37167c81d84c"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "bb47a7e38de17828d25ddcc46c0e9a5b8da3871e29c7b3f894124a983ce6f17f"
  end

  # Semantic search (ctx_semantic_search / embeddings) loads
  # libonnxruntime at runtime; lean-ctx resolves it from the
  # Homebrew prefix lib dir. Without this dependency the dylib is
  # absent and ORT init fails. See issue #544.
  depends_on "onnxruntime"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.26/lean-ctx-aarch64-apple-darwin.tar.gz"
      sha256 "9cfd062b41073e740a28da9f2d84d9c5972b7044f7af266eaf67ce9a775a6521"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.26/lean-ctx-cockpit-aarch64-apple-darwin.tar.gz"
        sha256 "9165ee5ac6b9194cc99e5e088ad877d9daaf8d132d6a224f7d365371658cf597"
      end
    else
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.26/lean-ctx-x86_64-apple-darwin.tar.gz"
      sha256 "335c589be434eb018069d72250c288c28896fa31721f0ceea0768df8fe936d59"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.26/lean-ctx-cockpit-x86_64-apple-darwin.tar.gz"
        sha256 "3479736dd0a8e49d4e7b5db109206f47968900e8dcdf6e0350ee2afa9232b9bc"
      end
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.26/lean-ctx-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "0047a2845d7a968d5a5b80f043d0dc8667c28a5a134b102aaab493a3be094399"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.26/lean-ctx-cockpit-aarch64-unknown-linux-gnu.tar.gz"
        sha256 "93ad6173e3e29dc3c32b3767f7b3b74b729cd87d6261ba46d7a6337e564a03f8"
      end
    else
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.26/lean-ctx-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "a74079863f03563eea9a01457d18e7db604c1ff136556528c0db9c5dceb66f06"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.26/lean-ctx-cockpit-x86_64-unknown-linux-gnu.tar.gz"
        sha256 "ec453af46837b8abd3411f12217d1a1aee8e68584b29527e1e3dc932f82d6fa5"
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
    assert_match "lean-ctx 3.12.26", shell_output("#{bin}/lean-ctx --version")
    assert_path_exists share/"lean-ctx/cockpit/manifest.json"
  end
end
