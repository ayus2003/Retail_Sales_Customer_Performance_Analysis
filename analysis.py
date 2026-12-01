import pandas as pd

def run_summary_analysis(path="data/processed/transformed_retail_sales.csv"):
    df = pd.read_csv(path)
    total_sales = df["Sales"].sum()
    total_profit = df["Profit"].sum()
    total_orders = df["Order ID"].nunique()
    total_customers = df["Customer ID"].nunique()
    aov = total_sales / total_orders
    margin = (total_profit / total_sales) * 100
    print(f"Total Revenue: ${total_sales:,.2f}")
    print(f"Total Profit:  ${total_profit:,.2f}")
    print(f"Total Orders:  {total_orders:,}")
    print(f"Customers:     {total_customers:,}")
    print(f"AOV:           ${aov:,.2f}")
    print(f"Profit Margin: {margin:.2f}%")

if __name__ == "__main__":
    run_summary_analysis()
