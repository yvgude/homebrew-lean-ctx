class LeanCtx < Formula
  desc "Local LeanCTX Context Gateway for AI systems"
  homepage "https://leanctx.com"
  version "3.12.32"
  # lean-ctx: Apache-2.0. Bundled LeanCTX Cockpit binary: LeanCTX Cockpit
  # EULA (LicenseRef-LeanCTX-Cockpit-EULA), which SPDX cannot express.
  license all_of: ["Apache-2.0", :cannot_represent]

  # Prebuilt bottles of the signed release binaries. Without them Homebrew
  # handles this formula as a source build and asks for current Command Line
  # Tools on macOS, although nothing is compiled.
  bottle do
    root_url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.32"
    sha256 cellar: :any_skip_relocation, arm64_monterey: "003affd98b6f1d75a6b20a477761c4a02b15c1f31f8d4d31c497870c057e5a7a"
    sha256 cellar: :any_skip_relocation, monterey: "1da2bf28546dc14c3b86e964ea2fdc59394c2f65963c4b72f2bd31022946866b"
    sha256 cellar: :any_skip_relocation, arm64_linux: "2a6250c8482af4988c8145ef7b08872b7bf6dd0fc6cc9cd098191308658ec804"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "e86bd4ba858bab95c4b9c87de399695f1f21bbac36e175cd24ddf1e1638210a0"
  end

  # Semantic search (ctx_semantic_search / embeddings) loads
  # libonnxruntime at runtime; lean-ctx resolves it from the
  # Homebrew prefix lib dir. Without this dependency the dylib is
  # absent and ORT init fails. See issue #544.
  depends_on "onnxruntime"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.32/lean-ctx-aarch64-apple-darwin.tar.gz"
      sha256 "f2037c07423de961905400240d0f25049a935d3fbb63e6e8f95387bed00c4cd4"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.32/lean-ctx-cockpit-aarch64-apple-darwin.tar.gz"
        sha256 "7253721a7b19e8f047d860f64c021dbbf8aa010f142e30e18b926370aa278c57"
      end
    else
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.32/lean-ctx-x86_64-apple-darwin.tar.gz"
      sha256 "d76df584745bc89e1da13ffc31f4547f92ca52be721e8dc56b1518af0a2620e1"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.32/lean-ctx-cockpit-x86_64-apple-darwin.tar.gz"
        sha256 "d945dcd90e0e2e4fbce5a777eb2dfa0bff61ac7f594979a748e02facbde1f5b7"
      end
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.32/lean-ctx-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "8eaf29b6db68df9974dddc92a54f188d667a4dcd94accbeee86d39744a9effdd"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.32/lean-ctx-cockpit-aarch64-unknown-linux-gnu.tar.gz"
        sha256 "64e0fe57733e98b508c1013aeb80863bddec7e9415879089d81e8141247d99f8"
      end
    else
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.32/lean-ctx-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "155d9baea993684d0561cc39149a9da2d0522e57e33e35cd46251811e3c6d070"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.32/lean-ctx-cockpit-x86_64-unknown-linux-gnu.tar.gz"
        sha256 "6dc64f844be36a55b67e99f812b6ab1845290b69ee83fae68dfb75824a1051d6"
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
    assert_match "lean-ctx 3.12.32", shell_output("#{bin}/lean-ctx --version")
    assert_path_exists share/"lean-ctx/cockpit/manifest.json"
  end
end
