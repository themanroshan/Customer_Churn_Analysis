# Customer Churn Analysis

I built this portfolio project to practice customer churn analysis using Excel, MySQL and Power BI. I used a public telecom practice dataset to compare customer groups and identify a possible retention priority.

## Workflow

I checked the customer records and missing values, kept the 11 zero-tenure customers with blank TotalCharges, and added churn and tenure groups in Excel. I used MySQL queries to check totals and compare groups, then built a Power BI report to explore churn by contract, tenure, internet service and payment method. I summarized the findings and possible retention ideas in Word.

## Project question

Which telecom customers leave, how much monthly billing do they represent, and who should receive a retention offer first?

First-year customers on month-to-month contracts are the first group to approach. They accounted for 1,994 of 7,043 customers (28.3%) and 1,024 of 1,869 departures (54.8%). Within this group, 51.4% left.

## Key findings

| Measure | Result |
| --- | ---: |
| Customers | 7,043 |
| Customers lost | 1,869 |
| Churn rate | 26.5% |
| Total monthly charges | $456,116.60 |
| Monthly charges attached to customers who left | $139,130.85 |
| Share of monthly charges attached to churn | 30.5% |

Customers who left represented a larger share of monthly billing than of the customer base. The billing figures use each customer's recorded monthly charge.

## Who left?

Each rate is the number who left divided by all customers in that group.

| Factor | Higher churn | Lower churn |
| --- | --- | --- |
| Contract | Month-to-month · 42.7% | Two-year · 2.8% |
| Tenure | 0–12 months · 47.4% | 49–72 months · 9.5% |
| Internet service | Fiber optic · 41.9% | No internet · 7.4% |
| Payment method | Electronic check · 45.3% | Automatic credit card · 15.2% |
| Tech support, among internet subscribers | Without support · 41.6% | With support · 15.2% |
| Gender | Female · 26.9% | Male · 26.2% |

The gender gap was only 0.7 percentage points. Contract and tenure offer a clearer basis for selecting a retention audience.

## Recommendations

1. Test a discount for first-year monthly customers who switch to a one-year contract. The 970 active customers in this group account for $47,785.05 in monthly charges. Compare retention and the cost of discounts with a group receiving the usual offer.
2. Investigate fiber pricing and service quality. Compare bills and service issues reported by customers who stayed and those who left before choosing an intervention.
3. Test a free tech support trial for new internet customers. Compare churn with a similar group receiving standard support.

## Data and method

This public telecom practice dataset contains 7,043 unique customer IDs. The CSV ends with one empty record, which was excluded. All 11 customers with blank TotalCharges had zero months of tenure. They were retained with their lifetime charges blank.

The Excel workbook adds a numeric churn flag (Yes = 1, No = 0) and four tenure bands (0–12, 13–24, 25–48 and 49–72 months). The [MySQL analysis](churn_analysis.sql) imports the CSV into the customers table and uses ten queries to check the totals and compare groups.

## Project files

| File | What it contains |
| --- | --- |
| [Telco_Customer_Churn_Dataset.csv](Telco_Customer_Churn_Dataset.csv) | Original customer records used for the analysis. |
| [Roshan_Task_modified.xlsx](Roshan_Task_modified.xlsx) | Open **Churn Summary** for the KPIs, retention group and cleaning notes. **Task 1** contains 7,043 customer rows and 23 columns, including **Churn Flag** and **Tenure Band**. **Task 2** through **Task 5** are the earlier Excel exercises. |
| [churn_analysis.sql](churn_analysis.sql) | MySQL import and ten analysis queries covering data quality, billing, churn rates and the retention group. |
| [Customer Churn.pbix](Customer%20Churn.pbix) | One-page Power BI report with four KPI cards and filters for contract, internet service and senior citizen status. |
| [Churn_Dashboard.png](Churn_Dashboard.png) | Screenshot of the report for viewing without Power BI Desktop. |

The [Tasks folder](Tasks/) contains six screenshots from the earlier Excel exercises. [Work_Summary.docx](Work_Summary.docx) documents those exercises.

Task 3 shows monthly charges for the 1,869 churned customers. Task 4 compares customer counts by gender and churn status; its image keeps the original exercise filename.

![Power BI dashboard showing churn by contract, tenure, internet service and payment method](Churn_Dashboard.png)

## Limits

This is a portfolio exercise using public practice data. It contains no dates, so monthly churn trends cannot be calculated. The group comparisons show associations. For example, differences in tenure or contract type could contribute to the lower churn among customers with tech support.

**Author:** Roshan Manjal

