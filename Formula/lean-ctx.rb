class LeanCtx < Formula
  desc "Local LeanCTX Context Gateway for AI systems"
  homepage "https://leanctx.com"
  version "3.12.28"
  # lean-ctx: Apache-2.0. Bundled LeanCTX Cockpit binary: LeanCTX Cockpit
  # EULA (LicenseRef-LeanCTX-Cockpit-EULA), which SPDX cannot express.
  license all_of: ["Apache-2.0", :cannot_represent]

  # Prebuilt bottles of the signed release binaries. Without them Homebrew
  # handles this formula as a source build and asks for current Command Line
  # Tools on macOS, although nothing is compiled.
  bottle do
    root_url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.28"
    sha256 cellar: :any_skip_relocation, arm64_monterey: "add47c8459d2af1bca2f4d434c16ac67056d740d445a0aadbe4d6e5e24e2a3f3"
    sha256 cellar: :any_skip_relocation, monterey: "9157a96063e09edefca25f0170c5e883fbbda72c966bfb8d786dd733251d6118"
    sha256 cellar: :any_skip_relocation, arm64_linux: "c3bda6123aa83b2129bda231769dda4a6bca784983c730f319183b481b1603ae"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "86ea7e906578f2ce324df8320732c98669864204cc67d8a2f572f30b80092b9a"
  end

  # Semantic search (ctx_semantic_search / embeddings) loads
  # libonnxruntime at runtime; lean-ctx resolves it from the
  # Homebrew prefix lib dir. Without this dependency the dylib is
  # absent and ORT init fails. See issue #544.
  depends_on "onnxruntime"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.28/lean-ctx-aarch64-apple-darwin.tar.gz"
      sha256 "76fdcb6fedaa499d38478f646724e796df03fa2fdb13c36511a9affdb2c4fd37"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.28/lean-ctx-cockpit-aarch64-apple-darwin.tar.gz"
        sha256 "8eac82f763e395fa1e126b30db0e06cffd1be8a14e0e3d7e0f1d6af5250bc6f6"
      end
    else
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.28/lean-ctx-x86_64-apple-darwin.tar.gz"
      sha256 "39afcf81fefd0335aa95828dcf794bb251e74f157df8f735afc28059d594e374"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.28/lean-ctx-cockpit-x86_64-apple-darwin.tar.gz"
        sha256 "03ca1525e13add2025613e56437b0454a3636605e86a0a1b4fa0b59d21509abc"
      end
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.28/lean-ctx-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "3ea9669befccbf157ede4be3f8b129fd17381633c57a7c8514afba6351f0f1f8"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.28/lean-ctx-cockpit-aarch64-unknown-linux-gnu.tar.gz"
        sha256 "f37c6548b5d9dbb3e61e4624cebfa697dfdd4410bdd6956b6a8b75693a0a99fe"
      end
    else
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.28/lean-ctx-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "3b7d23c897565d8facbcdd1f99d3793e29d94d423900b1528395647ac1155476"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.28/lean-ctx-cockpit-x86_64-unknown-linux-gnu.tar.gz"
        sha256 "e9d6ad6ac8c944dc5a58f4dca44591d89475a68a51469c842fd3158db5c4e8d4"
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
    assert_match "lean-ctx 3.12.28", shell_output("#{bin}/lean-ctx --version")
    assert_path_exists share/"lean-ctx/cockpit/manifest.json"
  end
end
