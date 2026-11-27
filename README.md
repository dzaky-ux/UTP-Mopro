# SAKU — Personal Finance Companion

SAKU is a responsive Flutter Web personal-finance dashboard for recording and understanding day-to-day cash flow.

## Included
- Responsive dashboard with current balance and monthly income/expense summaries.
- Six-month grouped bar chart comparing income and expenses.
- Transaction creation for income and expenses.
- Local browser persistence using Sembast Web.
- Activity list with search, type filters, and delete confirmation.
- Spending overview grouped by expense category.
- Insights with monthly cash-flow chart, savings rate, and top spending categories.
- Light, dark, and system appearance modes.

## Run locally
1. Extract the ZIP.
2. Open the `saku` folder in VS Code.
3. Run:

```bash
flutter pub get
flutter run -d chrome
```

For Microsoft Edge:

```bash
flutter run -d edge
```

## Notes
- Transaction data is stored locally in the browser on the same device/profile.
- Clearing browser site data can remove locally stored transactions.
- The charts are calculated from the transactions recorded in the app; no sample financial totals are hardcoded.
