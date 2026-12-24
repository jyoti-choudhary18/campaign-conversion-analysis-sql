"""Load the campaign data into SQLite, run every query in sql/, save tables and charts.

Usage: python analyze.py
"""
import sqlite3
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import pandas as pd

ROOT = Path(__file__).parent
BLUE, GREY = "#1F4E79", "#B8C4D0"


def build_database() -> sqlite3.Connection:
    df = pd.read_csv(ROOT / "data" / "bank-full.csv", sep=";")
    assert not df.isna().any().any(), "Unexpected missing values"
    assert set(df["y"]) == {"yes", "no"}, "Unexpected target values"
    df["converted"] = (df["y"] == "yes").astype(int)
    df = df.rename(columns={"campaign": "calls"}).drop(columns="y")
    con = sqlite3.connect(ROOT / "campaign.db")
    df.to_sql("customers", con, if_exists="replace", index=False)
    return con


def run_queries(con: sqlite3.Connection) -> dict[str, pd.DataFrame]:
    results = {}
    for path in sorted((ROOT / "sql").glob("*.sql")):
        table = pd.read_sql_query(path.read_text(), con)
        table.to_csv(ROOT / "results" / f"{path.stem}.csv", index=False)
        print(f"\n== {path.stem} ==\n{table.to_string(index=False)}")
        results[path.stem] = table
    return results


def save(fig, name: str) -> None:
    for ax in fig.axes:
        ax.spines[["top", "right"]].set_visible(False)
    fig.tight_layout()
    fig.savefig(ROOT / "charts" / name, dpi=150)
    plt.close(fig)


def draw_charts(results: dict[str, pd.DataFrame]) -> None:
    t = results["02_call_attempts"]
    fig, ax = plt.subplots(figsize=(8, 4.5))
    bars = ax.bar(t["attempt"], t["success_per_100_calls"], color=BLUE)
    ax.bar_label(bars, fmt="%.1f", padding=2)
    ax.set(title="Each repeat call is less likely to succeed", xlabel="Call attempt",
           ylabel="Subscriptions per 100 calls", xticks=t["attempt"])
    save(fig, "call_attempts.png")

    t = results["04_month_volume_vs_conversion"].copy()
    order = "jan feb mar apr may jun jul aug sep oct nov dec".split()
    t = t.set_index("month").loc[order]
    fig, (top, bottom) = plt.subplots(2, 1, figsize=(8, 6), sharex=True)
    top.bar(t.index, t["customers"], color=GREY)
    top.set(title="The busiest month had the lowest conversion", ylabel="Customers")
    bottom.bar(t.index, t["conversion_pct"], color=BLUE)
    bottom.set(ylabel="Conversion (%)")
    save(fig, "month_volume_vs_conversion.png")

    t = results["05_previous_outcome"].sort_values("conversion_pct")
    fig, ax = plt.subplots(figsize=(8, 3.8))
    bars = ax.barh(t["history"], t["conversion_pct"], color=BLUE)
    ax.bar_label(bars, fmt="%.1f%%", padding=3)
    ax.set(title="Past subscribers convert far more often", xlabel="Conversion (%)")
    save(fig, "previous_outcome.png")


if __name__ == "__main__":
    for folder in ("results", "charts"):
        (ROOT / folder).mkdir(exist_ok=True)
    connection = build_database()
    try:
        draw_charts(run_queries(connection))
    finally:
        connection.close()
