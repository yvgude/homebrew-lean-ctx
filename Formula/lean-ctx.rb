class LeanCtx < Formula
  desc "Local LeanCTX Context Gateway for AI systems"
  homepage "https://leanctx.com"
  version "3.12.14"
  # lean-ctx: Apache-2.0. Bundled LeanCTX Cockpit binary: LeanCTX Cockpit
  # EULA (LicenseRef-LeanCTX-Cockpit-EULA), which SPDX cannot express.
  license all_of: ["Apache-2.0", :cannot_represent]

  # Prebuilt bottles of the signed release binaries. Without them Homebrew
  # handles this formula as a source build and asks for current Command Line
  # Tools on macOS, although nothing is compiled.
  bottle do
    root_url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.14"
    sha256 cellar: :any_skip_relocation, arm64_monterey: "69fdc09dbcd1786d5c66c18b9d8cb8ae75ad507d707315ea3b65412ef60e950b"
    sha256 cellar: :any_skip_relocation, monterey: "24204a0fd59a0131cb23e25eeb326215766ccfde6049aa3801e14c4b6690d003"
    sha256 cellar: :any_skip_relocation, arm64_linux: "ada36c7f879127c4e69293164bcb3bc005b7a4c0ee4ed521101a3c16bb31e216"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "8968713d3b0b192e87d1c6862619a033c09a4e255c61153341a6a6aa5f798ac5"
  end

  # Semantic search (ctx_semantic_search / embeddings) loads
  # libonnxruntime at runtime; lean-ctx resolves it from the
  # Homebrew prefix lib dir. Without this dependency the dylib is
  # absent and ORT init fails. See issue #544.
  depends_on "onnxruntime"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.14/lean-ctx-aarch64-apple-darwin.tar.gz"
      sha256 "9a100bcbe0d64e8961cf4f8fb1642078f8b9a86d628e85b81bc047b0beef04f2"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.14/lean-ctx-cockpit-aarch64-apple-darwin.tar.gz"
        sha256 "a0ba230d6cbecf945bd107b70a1613372c3feb28251b2c6f83881b8a965cc46d"
      end
    else
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.14/lean-ctx-x86_64-apple-darwin.tar.gz"
      sha256 "cab32dc7f3181f230f71c96ace5cec105b42f20790b139403f63f84122da06fb"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.14/lean-ctx-cockpit-x86_64-apple-darwin.tar.gz"
        sha256 "003ecbd598f4565c688d0a2ba0cbfb78ea2e627f700c8413e7caf09fa02fcdcb"
      end
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.14/lean-ctx-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "a1121346b7c32b6d65ee499bad6915e3ce9689c19e38b469f6835303c7bff31b"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.14/lean-ctx-cockpit-aarch64-unknown-linux-gnu.tar.gz"
        sha256 "3f0f9fed6c4c9f20c02f09d6f1ec829b951a81748722b629978ad544cbf39e7b"
      end
    else
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.14/lean-ctx-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "624e4529b8902170f6a5d26502d73d2d957ad332e74444166f1b7fe827f6e3e1"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.14/lean-ctx-cockpit-x86_64-unknown-linux-gnu.tar.gz"
        sha256 "3342603f52e47c4b11b9f8e7d0dd09282aeb30bce8c4a9fa34ca3de0a96befd9"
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
    assert_match "lean-ctx 3.12.14", shell_output("#{bin}/lean-ctx --version")
    assert_path_exists share/"lean-ctx/cockpit/manifest.json"
  end
end
