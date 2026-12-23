.PHONY: help switch build check update fix-tcc clean format

# Default target
help:
	@echo "📦 My Dotfiles - Common Commands"
	@echo ""
	@echo "Usage: make [target]"
	@echo ""
	@echo "Targets:"
	@echo "  switch      - Build and switch to new configuration (darwin-rebuild)"
	@echo "  build       - Build configuration without switching"
	@echo "  check       - Check flake for errors"
	@echo "  update      - Update flake inputs"
	@echo "  fix-tcc     - Fix TCC permissions for yabai/skhd (macOS only)"
	@echo "  clean       - Run garbage collection"
	@echo "  format      - Format all Nix files"
	@echo "  help        - Show this help message"

# Build and switch to new configuration
switch:
	@echo "🚀 Building and switching to new configuration..."
	sudo darwin-rebuild switch --flake .#macbook-n1co-2

# Build without switching
build:
	@echo "🔨 Building configuration..."
	darwin-rebuild build --flake .#macbook-n1co-2

# Check flake
check:
	@echo "🔍 Checking flake..."
	nix flake check

# Update flake inputs
update:
	@echo "⬆️  Updating flake inputs..."
	nix flake update

# Fix TCC permissions (run after switch)
fix-tcc:
	@echo "🔧 Fixing TCC permissions for yabai and skhd..."
	@./scripts/fix-tcc-permissions.sh

# Garbage collection
clean:
	@echo "🗑️  Running garbage collection..."
	nix-collect-garbage -d

# Format Nix files
format:
	@echo "✨ Formatting Nix files..."
	nix fmt

# Convenience target: switch + fix-tcc
rebuild: switch fix-tcc
	@echo "✅ Rebuild complete with TCC permissions fixed!"
