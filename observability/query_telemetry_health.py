"""Queries Azure Monitor / Log Analytics Workspace telemetry for Operator feedback loops."""

import argparse
import json
import subprocess
import sys


DEFAULT_KQL = (
    "AppExceptions | where TimeGenerated > ago(24h) "
    "| summarize ExceptionCount = count() by AppRoleName | top 10 by ExceptionCount desc"
)


def run_log_analytics_query(workspace_id: str, query: str) -> list[dict]:
    """Execute a KQL query through Azure CLI monitor log-analytics extension."""
    cmd = [
        "az", "monitor", "log-analytics", "query",
        "--workspace", workspace_id,
        "--analytics-query", query,
        "--output", "json",
    ]
    result = subprocess.run(cmd, capture_output=True, text=True, check=True)
    return json.loads(result.stdout or "[]")


def main() -> int:
    parser = argparse.ArgumentParser(description="Summarize Azure Monitor & App Insights health.")
    parser.add_argument("--workspace-id", required=True, help="Log Analytics Workspace customer ID.")
    parser.add_argument("--query", default=DEFAULT_KQL, help="KQL query string.")
    parser.add_argument("--dry-run", action="store_true", help="Print query plan without invoking Azure CLI.")
    args = parser.parse_args()

    if args.dry_run:
        print(json.dumps({"workspace_id": args.workspace_id, "query": args.query, "mode": "dry-run"}, indent=2))
        return 0

    rows = run_log_analytics_query(args.workspace_id, args.query)
    print(json.dumps(rows, indent=2))
    return 0


if __name__ == "__main__":
    sys.exit(main())
