//
//  SummaryView.swift
//  ExpenseTracker
//
//  Created by Leandro Morita on 25/07/26.
//


import SwiftUI
import SwiftData

struct SummaryView: View {
    @Query(sort: \Expense.date, order: .reverse) private var expenses: [Expense]

    enum Period: String, CaseIterable {
        case month = "This Month"
        case all = "All Time"
    }

    @State private var period: Period = .month

    private var filteredExpenses: [Expense] {
        switch period {
        case .all:
            return expenses
        case .month:
            let calendar = Calendar.current
            let now = Date()
            return expenses.filter {
                calendar.isDate($0.date, equalTo: now, toGranularity: .month) &&
                calendar.isDate($0.date, equalTo: now, toGranularity: .year)
            }
        }
    }

    private var currenciesUsed: [String] {
        let set = Set(filteredExpenses.map { $0.currencyCode })
        let known = CurrencyOption.common.filter { set.contains($0) }
        let unknown = set.subtracting(CurrencyOption.common).sorted()
        return known + unknown
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Picker("Period", selection: $period) {
                        ForEach(Period.allCases, id: \.self) { Text($0.rawValue) }
                    }
                    .pickerStyle(.segmented)
                    .listRowInsets(EdgeInsets())
                    .padding(.vertical, 4)
                }

                if filteredExpenses.isEmpty {
                    ContentUnavailableView("No Expenses", systemImage: "chart.pie",
                        description: Text("Nothing to summarize for this period yet"))
                } else {
                    ForEach(currenciesUsed, id: \.self) { currency in
                        let items = filteredExpenses.filter { $0.currencyCode == currency }
                        let grandTotal = items.reduce(0) { $0 + $1.amount }

                        Section(currenciesUsed.count > 1 ? currency : "Total") {
                            HStack {
                                Text("Total").font(.headline)
                                Spacer()
                                Text(grandTotal, format: .currency(code: currency))
                                    .font(.title3.bold())
                            }

                            ForEach(categoryTotals(items: items), id: \.category) { entry in
                                categoryRow(entry: entry, currency: currency, grandTotal: grandTotal)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Summary")
        }
    }

    private struct CategoryTotal {
        let category: ExpenseCategory
        let total: Double
    }

    private func categoryTotals(items: [Expense]) -> [CategoryTotal] {
        let grouped = Dictionary(grouping: items, by: { $0.category })
        return ExpenseCategory.allCases.compactMap { category in
            guard let group = grouped[category], !group.isEmpty else { return nil }
            let total = group.reduce(0) { $0 + $1.amount }
            return CategoryTotal(category: category, total: total)
        }.sorted { $0.total > $1.total }
    }

    private func categoryRow(entry: CategoryTotal, currency: String, grandTotal: Double) -> some View {
        let fraction = grandTotal > 0 ? entry.total / grandTotal : 0
        return HStack {
            Image(systemName: entry.category.icon)
                .foregroundStyle(entry.category.color)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 4) {
                Text(entry.category.rawValue).font(.subheadline)
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color(.systemGray5))
                        Capsule().fill(entry.category.color)
                            .frame(width: max(4, geo.size.width * fraction))
                    }
                }
                .frame(height: 6)
            }
            Spacer()
            Text(entry.total, format: .currency(code: currency))
                .font(.subheadline.bold())
        }
    }
}
