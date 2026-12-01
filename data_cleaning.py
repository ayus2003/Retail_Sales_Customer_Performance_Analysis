import pandas as pd
import numpy as np

def clean_retail_data(input_path="data/raw/retail_sales.csv", output_path="data/processed/cleaned_retail_sales.csv"):
    df = pd.read_csv(input_path)
    before_rows = len(df)
    dups = df.duplicated().sum()
    df = df.drop_duplicates()
    df["Order Date"] = pd.to_datetime(df["Order Date"])
    df["Ship Date"] = pd.to_datetime(df["Ship Date"])
    for col in ["Sales", "Profit", "Quantity", "Discount"]:
        df[col] = pd.to_numeric(df[col], errors="coerce")
    for col in ["Ship Mode", "Segment", "Country", "City", "State", "Region", "Category", "Sub-Category", "Product Name"]:
        df[col] = df[col].astype(str).str.strip()
    df = df[df["Sales"] > 0]
    df.to_csv(output_path, index=False)
    print(f"Cleaned dataset saved: {before_rows} -> {len(df)} rows (Duplicates removed: {dups})")
    return df

if __name__ == "__main__":
    clean_retail_data()
