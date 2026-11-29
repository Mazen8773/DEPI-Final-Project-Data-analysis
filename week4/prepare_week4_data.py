import pandas as pd
import numpy as np

employees = pd.read_csv('Employee.csv')
reviews = pd.read_csv('PerformanceRating.csv')
employees.columns = [c.strip().lower().replace(' (','_').replace(')','').replace(' ','_') for c in employees.columns]
reviews.columns = [c.strip().lower().replace(' ','_') for c in reviews.columns]
employees['hiredate'] = pd.to_datetime(employees['hiredate'], errors='coerce')
reviews['reviewdate'] = pd.to_datetime(reviews['reviewdate'], errors='coerce')
employees = employees.drop_duplicates(subset=['employeeid'])
reviews = reviews.drop_duplicates(subset=['performanceid'])
reviews = reviews.merge(employees[['employeeid','hiredate']], on='employeeid', how='left', validate='many_to_one')
reviews['review_before_hire'] = reviews['reviewdate'] < reviews['hiredate']
# Keep flagged records; do not silently discard source observations.
rating_cols = ['environmentsatisfaction','jobsatisfaction','relationshipsatisfaction','worklifebalance','selfrating','managerrating','trainingopportunitieswithinyear','trainingopportunitiestaken']
agg = reviews.groupby('employeeid').agg(
    review_count=('performanceid','nunique'),
    first_review_date=('reviewdate','min'),
    last_review_date=('reviewdate','max'),
    review_before_hire_count=('review_before_hire','sum'),
    **{f'avg_{c}': (c,'mean') for c in rating_cols}
).reset_index()
employee_analysis = employees.merge(agg, on='employeeid', how='left')
employee_analysis['review_count'] = employee_analysis['review_count'].fillna(0).astype(int)
employee_analysis['review_before_hire_count'] = employee_analysis['review_before_hire_count'].fillna(0).astype(int)
employees.to_csv('Tableau_DimEmployee.csv', index=False)
reviews[['performanceid','employeeid','reviewdate']+rating_cols+['review_before_hire']].to_csv('Tableau_FactPerformanceRating.csv', index=False)
employee_analysis.to_csv('Tableau_EmployeeAnalysis.csv', index=False)
