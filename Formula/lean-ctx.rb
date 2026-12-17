class LeanCtx < Formula
  desc "Local LeanCTX Context Gateway for AI systems"
  homepage "https://leanctx.com"
  version "3.12.22"
  # lean-ctx: Apache-2.0. Bundled LeanCTX Cockpit binary: LeanCTX Cockpit
  # EULA (LicenseRef-LeanCTX-Cockpit-EULA), which SPDX cannot express.
  license all_of: ["Apache-2.0", :cannot_represent]

  # Prebuilt bottles of the signed release binaries. Without them Homebrew
  # handles this formula as a source build and asks for current Command Line
  # Tools on macOS, although nothing is compiled.
  bottle do
    root_url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.22"
    sha256 cellar: :any_skip_relocation, arm64_monterey: "eef5809cb7e375327934d119aebae04c051aa694b371311fc2a7e2cb25aed35c"
    sha256 cellar: :any_skip_relocation, monterey: "646ac8d35346a9fb277c4670c222127fb62103c35132e8963a4b0ef311d5a1d6"
    sha256 cellar: :any_skip_relocation, arm64_linux: "60562914b25a904db97e08ab2e73bdd2a351148fe35b24f3d50d18d1a5439e0c"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "123e783a238503e692832dc9a7d9b57fabb56b865b7b2f8a84b8404fd02089ff"
  end

  # Semantic search (ctx_semantic_search / embeddings) loads
  # libonnxruntime at runtime; lean-ctx resolves it from the
  # Homebrew prefix lib dir. Without this dependency the dylib is
  # absent and ORT init fails. See issue #544.
  depends_on "onnxruntime"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.22/lean-ctx-aarch64-apple-darwin.tar.gz"
      sha256 "1323bf116352d4926869b7456b36012956bef7b9827d6ee9c9dc562c420956de"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.22/lean-ctx-cockpit-aarch64-apple-darwin.tar.gz"
        sha256 "eeec0e2a80eb81cddcb591d548c656f4382d928a8948d720116103ec9f989b96"
      end
    else
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.22/lean-ctx-x86_64-apple-darwin.tar.gz"
      sha256 "d406839f139b8cacba990aa0656dd13f1464b5830d5d412c23cad9c0c612f81e"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.22/lean-ctx-cockpit-x86_64-apple-darwin.tar.gz"
        sha256 "debe55798f428f0ec9d7f40f481d4d9525505ca0da1b9d3ea1dfbbaddfa0960c"
      end
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.22/lean-ctx-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "b69d99e7ac2754e9e8c43afe5505f54dfec1e7ca336c8a62b62e63daea747917"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.22/lean-ctx-cockpit-aarch64-unknown-linux-gnu.tar.gz"
        sha256 "48282aeb0dba7c654d22a444031d68e014dccbafbee99c148244ef55f1c061df"
      end
    else
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.22/lean-ctx-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "9f05f8a2dc26ceec6ae16db565a7e5a516ad0fbceefade0db79c12ce2dd5ec83"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.22/lean-ctx-cockpit-x86_64-unknown-linux-gnu.tar.gz"
        sha256 "96b2c8f5a4ef9d017ac81e398426e07cfccca16538591cd86267d6c30dde31b8"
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
    assert_match "lean-ctx 3.12.22", shell_output("#{bin}/lean-ctx --version")
    assert_path_exists share/"lean-ctx/cockpit/manifest.json"
  end
end
