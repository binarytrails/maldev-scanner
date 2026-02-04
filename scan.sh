#!/bin/bash
set -e

TARGET="/scan/target"

echo "======================================"
echo "🔍 Starting repository security scan"
echo "======================================"

if [ ! -d "$TARGET" ]; then
  echo "❌ No target directory mounted at $TARGET"
  exit 1
fi

echo ""
echo "🦠 ClamAV malware scan"
clamscan -r "$TARGET" --infected --no-summary || true

echo ""
echo "🧬 YARA suspicious pattern scan"
yara -r /opt/yara-rules/malware_index.yar "$TARGET" || true

echo ""
echo "📦 Trivy dependency & supply-chain scan"
trivy fs "$TARGET" --severity HIGH,CRITICAL || true

echo ""
echo "🔑 TruffleHog secrets scan"
git config --global --add safe.directory "$TARGET/.git"
trufflehog --regex --entropy=False "$TARGET"

echo ""
echo "✅ Scan completed"
