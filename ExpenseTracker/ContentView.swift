//
//  ContentView.swift
//  ExpenseTracker
//
//  Created by Leandro Morita on 25/07/26.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Expense.date, order: .reverse) private var expenses: [Expense]

    @State private var showingAddExpense = false
    @State private var expenseToEdit: Expense?

    var body: some View {
        NavigationStack {
            List {
                if expenses.isEmpty {
                    ContentUnavailableView("No Expenses Yet", systemImage: "creditcard",
                        description: Text("Tap + to add your first expense"))
                } else {
                    ForEach(expenses) { expense in
                        HStack {
                            Image(systemName: expense.category.icon)
                                .foregroundStyle(expense.category.color)
                                .frame(width: 30)
                            VStack(alignment: .leading) {
                                Text(expense.category.rawValue).font(.headline)
                                if !expense.note.isEmpty {
                                    Text(expense.note).font(.subheadline).foregroundStyle(.secondary)
                                }
                            }
                            Spacer()
                            VStack(alignment: .trailing) {
                                Text(expense.amount, format: .currency(code: expense.currencyCode)).font(.headline)
                                Text(expense.date, style: .date).font(.caption).foregroundStyle(.secondary)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            expenseToEdit = expense
                        }
                    }
                    .onDelete(perform: deleteExpenses)
                }
            }
            .navigationTitle("Expenses")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showingAddExpense = true } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddExpense) {
                AddExpenseView()
            }
            .sheet(item: $expenseToEdit) { expense in
                AddExpenseView(expenseToEdit: expense)
            }
        }
    }

    private func deleteExpenses(at offsets: IndexSet) {
        for index in offsets { modelContext.delete(expenses[index]) }
    }
}
