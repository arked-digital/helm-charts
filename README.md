## Usage

[Helm](https://helm.sh) must be installed to use the charts.  Please refer to
Helm's [documentation](https://helm.sh/docs) to get started.

Once Helm has been set up correctly, add the repo as follows:

    helm repo add <alias> https://arked-digital.github.io/helm-charts

If you had already added this repo earlier, run `helm repo update` to retrieve
the latest versions of the packages.  You can then run `helm search repo
<alias>` to see the charts.

To install the <chart-name> chart:

    helm install my-<chart-name> <alias>/<chart-name>

To uninstall the chart:

    helm uninstall my-<chart-name>

## Verifying Charts Before Release

Before chart-releaser publishes your charts, you should verify them locally. You can use the provided verification script:

```bash
./verify-chart.sh
```

This script will:
1. ✅ Lint the chart for best practices and issues
2. ✅ Validate Chart.yaml structure
3. ✅ Test template rendering with default values
4. ✅ Test template rendering with custom values
5. ✅ Package the chart to ensure it's valid
6. ✅ Check dependencies (if any)

Alternatively, you can run these commands manually:

```bash
# Lint the chart
helm lint charts/cloudflare-ingress

# Test template rendering
helm template cloudflare-ingress charts/cloudflare-ingress

# Package the chart
helm package charts/cloudflare-ingress
```

### Important Notes for Chart-Releaser

Chart-releaser will automatically:
- Detect charts in the `charts/` directory
- Only publish charts with **new versions** (increment version in Chart.yaml)
- Create GitHub releases for each chart version
- Update the Helm repository index

**Before pushing to main:**
1. Increment the `version` field in `Chart.yaml` (e.g., from `0.0.1` to `0.0.2`)
2. Run `./verify-chart.sh` to ensure everything is valid
3. Commit your changes
4. Push to the `main` branch - chart-releaser will handle the rest

