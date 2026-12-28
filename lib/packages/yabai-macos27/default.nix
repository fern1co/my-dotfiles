# yabai with working `space --focus` on macOS 27 while SIP stays enabled.
#
# Upstream 7.1.25 plus its unreleased macOS 27 fixes, and a community patch from
# https://github.com/cktgho/yabai/commit/8bc81da2e0981559a18f764d5f2853b7ad62521c
# Drop this once an upstream release supports macOS 27:
# https://github.com/asmvik/yabai/issues/2842
#
# The scripting addition is built for arm64 only, so it can NOT be loaded into
# the Dock (that needs arm64e). It is unusable with SIP enabled anyway.
{
  yabai,
  fetchFromGitHub,
  apple-sdk_15,
  xxd,
}:
yabai.overrideAttrs (old: {
  src = fetchFromGitHub {
    owner = "asmvik";
    repo = "yabai";
    rev = "b96339d1f8c2bbb45387154da830e96c987a116c";
    hash = "sha256-1/mI43/LfrhZnpi4IFuZPjKvYQFOJ7fwADxEbFlqcjw=";
  };

  patches = [./space-focus.patch];

  postPatch = ''
    substituteInPlace makefile \
      --replace-fail "-arch x86_64" "" \
      --replace-fail "-arch arm64e" "-arch arm64" \
      --replace-fail "xcrun clang" "clang"
  '';

  nativeBuildInputs = old.nativeBuildInputs ++ [xxd];
  buildInputs = [apple-sdk_15];

  dontBuild = false;
  # The payload/loader rule has two targets, so parallel make runs it twice at once
  enableParallelBuilding = false;
  buildFlags = ["install"];
})
