import pandas as pd
import numpy as np

def transform_retail_data(input_path="data/processed/cleaned_retail_sales.csv", output_path="data/processed/transformed_retail_sales.csv"):
    df = pd.read_csv(input_path)
    df["Order Date"] = pd.to_datetime(df["Order Date"])
    df["Ship Date"] = pd.to_datetime(df["Ship Date"])
    df["Year"] = df["Order Date"].dt.year
    df["Month"] = df["Order Date"].dt.month
    df["Month_Name"] = df["Order Date"].dt.month_name()
    df["Quarter"] = df["Order Date"].dt.quarter
    df["Profit_Margin"] = np.where(df["Sales"] != 0, (df["Profit"] / df["Sales"]) * 100, 0).round(2)
    df["Order_Value"] = df["Sales"]
    df["Shipping_Days"] = (df["Ship Date"] - df["Order Date"]).dt.days
    cust_spend = df.groupby("Customer ID")["Sales"].transform("sum")
    df["Customer_Total_Spend"] = cust_spend.round(2)
    df["Customer_Segment"] = pd.cut(df["Customer_Total_Spend"], bins=[-np.inf, 600, 1500, np.inf], labels=["Low Value", "Medium Value", "High Value"])
    df["Sales_Category"] = pd.cut(df["Sales"], bins=[-np.inf, 400, 1200, np.inf], labels=["Low Sales", "Medium Sales", "High Sales"])
    df["Profit_Category"] = np.where(df["Profit"] < 0, "Loss", np.where(df["Profit_Margin"] < 10, "Low Margin", "Healthy Profit"))
    cust_orders = df.groupby("Customer ID")["Order ID"].transform("nunique")
    df["Customer_Type"] = np.where(cust_orders > 1, "Repeat Customer", "One-Time Customer")
    prod_margin_avg = df.groupby("Product ID")["Profit_Margin"].transform("mean")
    df["Product_Performance"] = np.where(prod_margin_avg >= 13, "High Margin Star", np.where(prod_margin_avg >= 11, "Core Performer", "Margin Watch"))
    df["Order_Size"] = pd.cut(df["Quantity"], bins=[0, 2, 5, np.inf], labels=["Small (1-2)", "Medium (3-5)", "Bulk (6+)"])
    df.to_csv(output_path, index=False)
    print(f"Transformed dataset saved with {df.shape[1]} columns.")
    return df

if __name__ == "__main__":
    transform_retail_data()
