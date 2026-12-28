# claude-powerline, copied from nixpkgs master because the pinned nixpkgs does
# not have it yet. Use pkgs.claude-powerline once flake.lock is updated.
{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
}:
buildNpmPackage (finalAttrs: {
  pname = "claude-powerline";
  version = "1.34.0";

  src = fetchFromGitHub {
    owner = "Owloops";
    repo = "claude-powerline";
    tag = "v${finalAttrs.version}";
    hash = "sha256-KpDqob7RONJHHIS9q2pFAVCkO84XXPi+40P3WrNRHdA=";
  };

  npmDepsHash = "sha256-8j8h3Z+drIWzEKyCO4Bkyy07YulyBQcEPA75BIynjYc=";

  meta = {
    description = "Vim-style powerline statusline for Claude Code";
    homepage = "https://github.com/Owloops/claude-powerline";
    license = lib.licenses.mit;
    mainProgram = "claude-powerline";
  };
})
