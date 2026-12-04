class LeanCtx < Formula
  desc "Local LeanCTX Context Gateway for AI systems"
  homepage "https://leanctx.com"
  version "3.12.12"
  # lean-ctx: Apache-2.0. Bundled LeanCTX Cockpit binary: LeanCTX Cockpit
  # EULA (LicenseRef-LeanCTX-Cockpit-EULA), which SPDX cannot express.
  license all_of: ["Apache-2.0", :cannot_represent]

  # Prebuilt bottles of the signed release binaries. Without them Homebrew
  # handles this formula as a source build and asks for current Command Line
  # Tools on macOS, although nothing is compiled.
  bottle do
    root_url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.12"
    sha256 cellar: :any_skip_relocation, arm64_monterey: "2c236d18408d87383d1339e72700a06589dffc45224acc1768a4adb55fde8f44"
    sha256 cellar: :any_skip_relocation, monterey: "8b206f7fdb438d65c28b17bdf488f1051bacd957d72c01d27a5ce76fba048eba"
    sha256 cellar: :any_skip_relocation, arm64_linux: "1a53b5f39a51e53b6fb8435f4ee3f38a1356f7031c39c7c50b1d0db753de492c"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "0ee105f587ebff22712690385fbd2a21855ed15dc9163a2dcebb5804b5b76252"
  end

  # Semantic search (ctx_semantic_search / embeddings) loads
  # libonnxruntime at runtime; lean-ctx resolves it from the
  # Homebrew prefix lib dir. Without this dependency the dylib is
  # absent and ORT init fails. See issue #544.
  depends_on "onnxruntime"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.12/lean-ctx-aarch64-apple-darwin.tar.gz"
      sha256 "07878c5b572b9778ffe8201080a0acc134fe0b6918410ec575671aff6a6a9166"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.12/lean-ctx-cockpit-aarch64-apple-darwin.tar.gz"
        sha256 "4c67b629187adf2997156dd457044a05b3cac9069d23a2631b52af386ae02333"
      end
    else
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.12/lean-ctx-x86_64-apple-darwin.tar.gz"
      sha256 "9a53cbc7e3515b6f457c7e6f531a690419bd8ccf24565861a79545183d028624"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.12/lean-ctx-cockpit-x86_64-apple-darwin.tar.gz"
        sha256 "3ea6cc19de0ba03dd55126e0eab31c170e9673042449f4f1092c326d299b732c"
      end
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.12/lean-ctx-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "508e6a474ab28944608a6ca24c27fe600ccd4b4aa70ee27643f521c081ee833d"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.12/lean-ctx-cockpit-aarch64-unknown-linux-gnu.tar.gz"
        sha256 "d5c0f92a76844bb1713f8fd34a36d176ce16d974447546a6bbce8d98deda6304"
      end
    else
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.12/lean-ctx-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "78355b01ef75820ffc4a6afdc03679f7ac6a3bc7ece4d37adb669a561f5653de"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.12/lean-ctx-cockpit-x86_64-unknown-linux-gnu.tar.gz"
        sha256 "8357243228ad2bbb984f2b683c372982f450dfd3cb63f1753aa5aa4ce7193a22"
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
    assert_match "lean-ctx 3.12.12", shell_output("#{bin}/lean-ctx --version")
    assert_path_exists share/"lean-ctx/cockpit/manifest.json"
  end
end
