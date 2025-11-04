#!/bin/bash
# Script to verify Helm charts before chart-releaser publishes them

set -e

CHART_DIR="charts/cloudflare-ingress"
CHART_NAME=$(basename "$CHART_DIR")

echo "🔍 Verifying Helm chart: $CHART_NAME"
echo ""

# 1. Lint the chart
echo "📋 Step 1: Linting chart..."
helm lint "$CHART_DIR"
if [ $? -eq 0 ]; then
    echo "✅ Chart linting passed"
else
    echo "❌ Chart linting failed"
    exit 1
fi
echo ""

# 2. Validate Chart.yaml structure
echo "📋 Step 2: Validating Chart.yaml..."
if [ ! -f "$CHART_DIR/Chart.yaml" ]; then
    echo "❌ Chart.yaml not found"
    exit 1
fi

# Check required fields
required_fields=("apiVersion" "name" "version" "description")
for field in "${required_fields[@]}"; do
    if ! grep -q "^${field}:" "$CHART_DIR/Chart.yaml"; then
        echo "❌ Missing required field: $field in Chart.yaml"
        exit 1
    fi
done
echo "✅ Chart.yaml structure is valid"
echo ""

# 3. Test template rendering
echo "📋 Step 3: Testing template rendering..."
helm template "$CHART_NAME" "$CHART_DIR" > /dev/null
if [ $? -eq 0 ]; then
    echo "✅ Templates render successfully"
else
    echo "❌ Template rendering failed"
    exit 1
fi
echo ""

# 4. Test template rendering with values
echo "📋 Step 4: Testing template rendering with custom values..."
helm template "$CHART_NAME" "$CHART_DIR" --set replicas=2 > /dev/null
if [ $? -eq 0 ]; then
    echo "✅ Templates render with custom values"
else
    echo "❌ Template rendering with custom values failed"
    exit 1
fi
echo ""

# 5. Package the chart
echo "📋 Step 5: Packaging chart..."
mkdir -p .packages
helm package "$CHART_DIR" --destination .packages
if [ $? -eq 0 ]; then
    echo "✅ Chart packaged successfully"
    PACKAGE_FILE=$(ls -t .packages/${CHART_NAME}-*.tgz | head -1)
    echo "   Package: $PACKAGE_FILE"
    # Clean up package
    rm -f "$PACKAGE_FILE"
    rmdir .packages 2>/dev/null || true
else
    echo "❌ Chart packaging failed"
    exit 1
fi
echo ""

# 6. Verify chart dependencies (if any)
if [ -f "$CHART_DIR/Chart.lock" ] || [ -f "$CHART_DIR/requirements.yaml" ]; then
    echo "📋 Step 6: Checking dependencies..."
    helm dependency update "$CHART_DIR" > /dev/null 2>&1
    if [ $? -eq 0 ]; then
        echo "✅ Dependencies resolved"
    else
        echo "⚠️  Dependency check had issues (may be okay if no dependencies)"
    fi
    echo ""
fi

echo "🎉 All verification steps passed! Chart is ready for chart-releaser."
echo ""
echo "📝 Next steps:"
echo "   1. Ensure Chart.yaml version is incremented from previous release"
echo "   2. Commit and push to main branch"
echo "   3. Chart-releaser will automatically detect and publish the chart"

