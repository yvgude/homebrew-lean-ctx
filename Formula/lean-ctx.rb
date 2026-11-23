class LeanCtx < Formula
  desc "Local engine for the LeanCTX Context Gateway for AI Systems"
  homepage "https://leanctx.com"
  version "3.12.7"
  # Engine: Apache-2.0. Bundled LeanCTX Cockpit binary: LeanCTX Cockpit
  # EULA (LicenseRef-LeanCTX-Cockpit-EULA), which SPDX cannot express.
  license all_of: ["Apache-2.0", :cannot_represent]

  # Semantic search (ctx_semantic_search / embeddings) loads
  # libonnxruntime at runtime; the engine resolves it from the
  # Homebrew prefix lib dir. Without this dependency the dylib is
  # absent and ORT init fails. See issue #544.
  depends_on "onnxruntime"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.7/lean-ctx-aarch64-apple-darwin.tar.gz"
      sha256 "1e16b536b9a8a3c2548e0bd5ecd27316001d4c8747daa3beaa70ae56a10de2c5"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.7/lean-ctx-cockpit-aarch64-apple-darwin.tar.gz"
        sha256 "bb9251a4f97fff1a33a36c311dfdcb1b0d4b7e030da839f6876353022c3118e2"
      end
    else
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.7/lean-ctx-x86_64-apple-darwin.tar.gz"
      sha256 "b641d351247ad6c1b265c70b14cecf63aa3ae6390b95e70554e40c73b7a9e2ff"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.7/lean-ctx-cockpit-x86_64-apple-darwin.tar.gz"
        sha256 "11b10413e620e60e4093b069d996686716138a6b88ffad547dc8783e8cc9b633"
      end
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.7/lean-ctx-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "621e0ff6571e19113e460e024822a82d16835ec4b82160df65129e171eb6da25"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.7/lean-ctx-cockpit-aarch64-unknown-linux-gnu.tar.gz"
        sha256 "576daa05a45dc4208a164e41c952390aacd875eddb8aca9095125316aaa8caca"
      end
    else
      url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.7/lean-ctx-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "95b13d66213f0e07265055e750ced63801d20df541c308960cf7b04a6096ca2d"

      resource "cockpit" do
        url "https://github.com/yvgude/lean-ctx/releases/download/v3.12.7/lean-ctx-cockpit-x86_64-unknown-linux-gnu.tar.gz"
        sha256 "fb523e9974e06d55349c833cb60ee5b37dd4c2504372b0f94204cb07b2e44b88"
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
      The lean-ctx engine is licensed under Apache-2.0.
      The bundled LeanCTX Cockpit (lean-ctx cockpit) is free to use, including
      commercially, under the LeanCTX Cockpit EULA; it is not open source.
    TEXT
  end

  test do
    assert_match "lean-ctx 3.12.7", shell_output("#{bin}/lean-ctx --version")
    assert_path_exists share/"lean-ctx/cockpit/manifest.json"
  end
end
