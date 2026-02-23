#!/bin/bash
# Claude Auth Key Generator
# 用法: ./generate-auth.sh

echo "🔑 Claude Auth Key Generator"
echo "=========================="
echo ""

# Check if claude is installed
if ! command -v claude &> /dev/null; then
    echo "❌ Claude Code CLI not installed"
    echo "Install: npm install -g @anthropic-ai/claude-code"
    exit 1
fi

# Check current status
echo "📋 Current status:"
claude auth status
echo ""

# Check if already logged in
STATUS=$(claude auth status 2>&1 | grep -o '"loggedIn": true')
if [ -n "$STATUS" ]; then
    echo "✅ Already logged in!"
    echo ""
    read -p "Generate new auth key anyway? (y/n): " REGEN
    if [ "$REGEN" != "y" ]; then
        echo "Done."
        exit 0
    fi
fi

echo ""
echo "🔄 Generating new OAuth authorization..."
echo "   A browser window will open."
echo "   If it doesn't, copy the URL shown below."
echo ""

claude auth login

echo ""
echo "📋 Updated status:"
claude auth status
