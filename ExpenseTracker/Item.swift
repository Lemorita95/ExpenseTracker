//
//  Item.swift
//  ExpenseTracker
//
//  Created by Leandro Morita on 25/07/26.
//

import Foundation
import SwiftData
import SwiftUI

enum ExpenseCategory: String, Codable, CaseIterable, Identifiable {
    case food = "Food"
    case rent = "Rent"
    case bills = "Bills"
    case leisure = "Leisure"
    case health = "Health"
    case transport = "Transport"
    case clothing = "Clothing"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .food: return "fork.knife"
        case .rent: return "house.fill"
        case .bills: return "doc.text.fill"
        case .leisure: return "beach.umbrella.fill"
        case .health: return "heart.fill"
        case .transport: return "car.fill"
        case .clothing: return "tshirt.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .food: return .orange
        case .transport: return .blue
        case .bills: return .indigo
        case .health: return .red
        case .rent: return .brown
        case .leisure: return .green
        case .clothing: return .pink
        }
    }
}

enum CurrencyOption {
    static let common = ["SEK", "BRL", "USD", "EUR"]

    static func symbol(for code: String) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = code
        return formatter.currencySymbol ?? code
    }
}

@Model
final class Expense {
    var amount: Double
    var category: ExpenseCategory
    var note: String
    var date: Date
    var currencyCode: String = "SEK"

    init(amount: Double, category: ExpenseCategory, note: String = "", date: Date = .now, currencyCode: String = "SEK") {
        self.amount = amount
        self.category = category
        self.note = note
        self.date = date
        self.currencyCode = currencyCode
    }
}
