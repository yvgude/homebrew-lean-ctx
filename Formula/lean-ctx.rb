class LeanCtx < Formula
  desc "Local LeanCTX Context Gateway for AI systems"
  homepage "https://leanctx.com"
  version "3.12.13"
  # lean-ctx: Apache-2.0. Bundled LeanCTX Cockpit binary: LeanCTX Cockpit
  # EULA (LicenseRef-LeanCTX-Cockpit-EULA), which SPDX cannot express.
  license all_of: ["Apache-2.0", :cannot_represent]

  # Prebuilt bottles of the signed release binaries. Without them Homebrew
  # handles this formula as a source build and asks for current Command Line
  # Tools on macOS, although nothing is compiled.
  bottle do
    root_url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.13"
    sha256 cellar: :any_skip_relocation, arm64_monterey: "8327be0422a2030628e168a0cf50bc160d27b0f4a98b1022211292a797bb3322"
    sha256 cellar: :any_skip_relocation, monterey: "54ca157bb3076c2888fb8a040e36cfa8ef53f6bb68303d55d2ea4302097d881f"
    sha256 cellar: :any_skip_relocation, arm64_linux: "141ba8e017c5266b72682dbcf83eb29e73d59adc4076e654e6b1d6cc51a837e2"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "025aeb598dd82c892226f279818e857a15dc3de55905df7a54a744a3f654c43c"
  end

  # Semantic search (ctx_semantic_search / embeddings) loads
  # libonnxruntime at runtime; lean-ctx resolves it from the
  # Homebrew prefix lib dir. Without this dependency the dylib is
  # absent and ORT init fails. See issue #544.
  depends_on "onnxruntime"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.13/lean-ctx-aarch64-apple-darwin.tar.gz"
      sha256 "0efa6e4148e670c13f4198c9b49d6d26802ef763d785ba28ed7f99c82d944669"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.13/lean-ctx-cockpit-aarch64-apple-darwin.tar.gz"
        sha256 "1ae6d7b3f0e8f82e3b619b6336f8343a1389437f8ab8d9f95dc41ec19faff468"
      end
    else
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.13/lean-ctx-x86_64-apple-darwin.tar.gz"
      sha256 "a03fc7e31e166e7132d1c04242271513f3eb8fc9b8c16d7c4b14dc35f2ae608b"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.13/lean-ctx-cockpit-x86_64-apple-darwin.tar.gz"
        sha256 "89df92f32ee9eeea42cf0ffe082d509bebc3b58f511e74a5421deb80a5a22f29"
      end
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.13/lean-ctx-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "21995d9ad84019617eed014c8688f110ef0b76db4cf26dc226e6f3c804959324"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.13/lean-ctx-cockpit-aarch64-unknown-linux-gnu.tar.gz"
        sha256 "016f9ea16d9fe37509dc61f1b0bcbb001d3cf288678dcba9ab4d6a3eabf3a7c4"
      end
    else
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.13/lean-ctx-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "252352ac1515125176e0adb327dbdf998d37ad13a1ed1eadb5830dec4b84ba6e"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.13/lean-ctx-cockpit-x86_64-unknown-linux-gnu.tar.gz"
        sha256 "8198b9d2da9b34cae7c94b3bb41996b34a117978a212caff508e13756620da6d"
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
    assert_match "lean-ctx 3.12.13", shell_output("#{bin}/lean-ctx --version")
    assert_path_exists share/"lean-ctx/cockpit/manifest.json"
  end
end
