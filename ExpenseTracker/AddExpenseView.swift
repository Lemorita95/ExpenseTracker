//
//  AddExpenseView.swift
//  ExpenseTracker
//
//  Created by Leandro Morita on 25/07/26.
//


import SwiftUI
import SwiftData

struct AddExpenseView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    var expenseToEdit: Expense?

    @AppStorage("lastUsedCurrency") private var lastUsedCurrency: String = "SEK"

    @State private var amountText: String = ""
    @State private var category: ExpenseCategory = .food
    @State private var note: String = ""
    @State private var date: Date = .now
    @State private var currencyCode: String = "SEK"
    @State private var showingDeleteConfirmation = false
    @State private var hasLoaded = false

    private var isEditing: Bool { expenseToEdit != nil }

    var body: some View {
        NavigationStack {
            Form {
                Section("Amount") {
                    TextField("0.00", text: $amountText)
                        .keyboardType(.decimalPad)
                    Picker("Currency", selection: $currencyCode) {
                        ForEach(CurrencyOption.common, id: \.self) { code in
                            Text("\(code)  (\(CurrencyOption.symbol(for: code)))").tag(code)
                        }
                    }
                }
                Section("Category") {
                    Picker("Category", selection: $category) {
                        ForEach(ExpenseCategory.allCases) { cat in
                            HStack {
                                Image(systemName: cat.icon).foregroundStyle(cat.color)
                                Text(cat.rawValue)
                            }
                            .tag(cat)
                        }
                    }
                    .pickerStyle(.navigationLink)
                }
                Section("Details") {
                    TextField("Note (optional)", text: $note)
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                }

                if isEditing {
                    Section {
                        Button(role: .destructive) {
                            showingDeleteConfirmation = true
                        } label: {
                            HStack {
                                Spacer()
                                Text("Delete Expense")
                                Spacer()
                            }
                        }
                    }
                }
            }
            .navigationTitle(isEditing ? "Edit Expense" : "Add Expense")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(Double(amountText.replacingOccurrences(of: ",", with: ".")) == nil)
                }
            }
            .onAppear { loadExistingValuesIfNeeded() }
            .alert("Delete this expense?", isPresented: $showingDeleteConfirmation) {
                Button("Delete", role: .destructive) { deleteExpense() }
                Button("Cancel", role: .cancel) { }
            } message: {
                Text("This can't be undone.")
            }
        }
    }

    private func loadExistingValuesIfNeeded() {
        guard !hasLoaded else { return }
        hasLoaded = true

        if let expense = expenseToEdit {
            amountText = String(expense.amount)
            category = expense.category
            note = expense.note
            date = expense.date
            currencyCode = expense.currencyCode
        } else {
            currencyCode = lastUsedCurrency
        }
    }

    private func save() {
        guard let amount = Double(amountText.replacingOccurrences(of: ",", with: ".")) else { return }

        if let expense = expenseToEdit {
            expense.amount = amount
            expense.category = category
            expense.note = note
            expense.date = date
            expense.currencyCode = currencyCode
        } else {
            modelContext.insert(Expense(amount: amount, category: category, note: note, date: date, currencyCode: currencyCode))
        }
        lastUsedCurrency = currencyCode
        dismiss()
    }

    private func deleteExpense() {
        guard let expense = expenseToEdit else { return }
        modelContext.delete(expense)
        dismiss()
    }
}
