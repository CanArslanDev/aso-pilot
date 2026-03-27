#!/bin/bash
# ASO Pilot — Weekly Report Automation
#
# Runs the weekly check workflow via Claude Code CLI and saves the report.
#
# Schedule with cron:
#   crontab -e
#   0 9 * * 1 /path/to/aso-pilot/ci/weekly-report.sh >> /path/to/aso-pilot/ci/weekly-report.log 2>&1
#
# Or use the launchd plist template (ci/launchd-template.plist) for macOS.
#
# Requirements:
#   - claude CLI installed and authenticated (npm install -g @anthropic-ai/claude-code)
#   - Astro macOS app running (for keyword data)
#   - ASO Pilot project configured (config/app.yaml exists)
#
# Note: Astro MCP and ASC/gplay CLIs require local execution.
# This script will NOT work on remote CI servers for those tools.
# RevenueCat MCP works remotely.

set -euo pipefail

# Navigate to project root (one level up from ci/)
PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$PROJECT_DIR"

# Timestamp for logging
TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')
echo "[$TIMESTAMP] Starting weekly ASO report..."

# Verify config exists
if [ ! -f "config/app.yaml" ]; then
    echo "[$TIMESTAMP] ERROR: config/app.yaml not found. Run the first-run workflow first."
    exit 1
fi

# Verify claude CLI is available
if ! command -v claude &> /dev/null; then
    echo "[$TIMESTAMP] ERROR: claude CLI not found. Install with: npm install -g @anthropic-ai/claude-code"
    exit 1
fi

# Run the weekly check workflow via Claude
# --allowedTools restricts which tools Claude can use for safety in automated mode
claude -p "Run the weekly check workflow (workflows/weekly-check.md). \
Load the app config, pull keyword rankings from Astro, compare with the previous baseline, \
pull revenue data if RevenueCat is connected, generate the weekly report, \
and save everything to history/ and data/reports/. \
Use today's date for all file names." \
    --allowedTools "Bash(read_only),Read,Write,Glob,Grep,mcp__astro__list_apps,mcp__astro__get_app_keywords,mcp__astro__search_rankings,mcp__astro__get_app_ratings,mcp__revenuecat__get-overview-metrics,mcp__revenuecat__get-chart-data"

EXIT_CODE=$?
TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')

if [ $EXIT_CODE -eq 0 ]; then
    echo "[$TIMESTAMP] Weekly report completed successfully."

    # Check if report was generated
    REPORT_DATE=$(date '+%Y-%m-%d')
    REPORT_FILE="data/reports/weekly_report_${REPORT_DATE}.md"
    if [ -f "$REPORT_FILE" ]; then
        echo "[$TIMESTAMP] Report saved to: $REPORT_FILE"
    else
        echo "[$TIMESTAMP] WARNING: Report file not found at $REPORT_FILE"
    fi
else
    echo "[$TIMESTAMP] ERROR: Weekly report failed with exit code $EXIT_CODE"
    exit $EXIT_CODE
fi
