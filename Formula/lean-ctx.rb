class LeanCtx < Formula
  desc "Local LeanCTX Context Gateway for AI systems"
  homepage "https://leanctx.com"
  version "3.12.8"
  # lean-ctx: Apache-2.0. Bundled LeanCTX Cockpit binary: LeanCTX Cockpit
  # EULA (LicenseRef-LeanCTX-Cockpit-EULA), which SPDX cannot express.
  license all_of: ["Apache-2.0", :cannot_represent]

  # Prebuilt bottles of the signed release binaries. Without them Homebrew
  # handles this formula as a source build and asks for current Command Line
  # Tools on macOS, although nothing is compiled.
  bottle do
    root_url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.8"
    sha256 cellar: :any_skip_relocation, arm64_monterey: "e544531e5e402d78fddf91113393e3af1975a1ae96e21afe49755f1e41f7d396"
    sha256 cellar: :any_skip_relocation, monterey: "db790245ee0e468c6c7e87bc278f127b7328db7b592690da4a4745f08d08101f"
    sha256 cellar: :any_skip_relocation, arm64_linux: "dc3d20b52ed4245ed3103df35b74eb027cd555273d73508bad452f1466ef1e32"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "0beb363138ed329e046a456c54c25b8129df2d6d3cae9ee5494c00981df83246"
  end

  # Semantic search (ctx_semantic_search / embeddings) loads
  # libonnxruntime at runtime; lean-ctx resolves it from the
  # Homebrew prefix lib dir. Without this dependency the dylib is
  # absent and ORT init fails. See issue #544.
  depends_on "onnxruntime"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.8/lean-ctx-aarch64-apple-darwin.tar.gz"
      sha256 "3a9c915894780267769b3a2c708e39ae3662173dc94cb0e4da04eafdd2a859c6"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.8/lean-ctx-cockpit-aarch64-apple-darwin.tar.gz"
        sha256 "aaaf2c413adf32316317d3fa7318f3c8299d40fd7850c7d5fa23e638c0ab77a3"
      end
    else
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.8/lean-ctx-x86_64-apple-darwin.tar.gz"
      sha256 "24269c6f335b385523690d4c0c804e869a3de1cff0702ea6b06ce6b21c0f3354"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.8/lean-ctx-cockpit-x86_64-apple-darwin.tar.gz"
        sha256 "f2e1001ea643a877a6945bcc5c652abbdec35beeee134f6fe4b4824ff76b3fef"
      end
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.8/lean-ctx-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "443033af4f853cace98b6470c55da5cbea02cecdd7ab40c7dfb95cb5f73e6c15"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.8/lean-ctx-cockpit-aarch64-unknown-linux-gnu.tar.gz"
        sha256 "4744e2e4df3b59a0c13df765a225590165f4e99af8b70d4208faca7f58e6aedd"
      end
    else
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.8/lean-ctx-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "b41db28384b5182e3d12b8326271b86a8c025534bd48ac8729f94f5d80728f1d"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.8/lean-ctx-cockpit-x86_64-unknown-linux-gnu.tar.gz"
        sha256 "eda43e7580eea736cc439bedbc086d4ae47dd2fadb9958feaf35d0184041a6f7"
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
    assert_match "lean-ctx 3.12.8", shell_output("#{bin}/lean-ctx --version")
    assert_path_exists share/"lean-ctx/cockpit/manifest.json"
  end
end
