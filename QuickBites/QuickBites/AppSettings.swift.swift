//
//  AppSettings.swift.swift
//  QuickBites
//
//  Created by Karakat Tursynbayeva on 11/5/26.
//

import Foundation
import SwiftUI
import Combine

enum AppLocale: String, CaseIterable, Identifiable {
    case english = "en"
    case russian = "ru"
    case kazakh = "kk"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .english: return "English"
        case .russian: return "Русский"
        case .kazakh: return "Қазақша"
        }
    }

    var shortTitle: String {
        switch self {
        case .english: return "EN"
        case .russian: return "RU"
        case .kazakh: return "KZ"
        }
    }
}

@MainActor
final class AppSettings: ObservableObject {
    @AppStorage("quickbites.language")
    private var storedLanguage = AppLocale.english.rawValue

    @Published var language: AppLocale = .english {
        didSet {
            storedLanguage = language.rawValue
        }
    }

    init() {
        language = AppLocale(rawValue: storedLanguage) ?? .english
    }

    func text(_ key: String) -> String {
        if key.hasPrefix("HTTP "), let separator = key.range(of: ": ") {
            let prefix = String(key[..<separator.upperBound])
            let detail = String(key[separator.upperBound...])
            return prefix + LanguageManager.localizedString(detail, language: language)
        }
        return LanguageManager.localizedString(key, language: language)
    }

    func format(_ key: String, _ arguments: String...) -> String {
        formatArguments(key, arguments)
    }

    func formatArguments(_ key: String, _ arguments: [String]) -> String {
        String(format: text(key), locale: Locale(identifier: language.rawValue), arguments: arguments.map { $0 as CVarArg })
    }

    func notification(_ item: NotificationItem) -> String {
        let templates = [
            "ORDER_READY": "Your order is ready for pickup. Order #%@.",
            "NEW_ORDER": "New Order #%@ has been placed.",
            "ORDER_CANCELLED": "Order #%@ was cancelled by the customer.",
            "NEW_FEEDBACK": "New customer feedback for Order #%@."
        ]
        guard let template = templates[item.type],
              let match = item.message.range(of: "#[0-9]+", options: .regularExpression) else {
            return item.message
        }
        let number = String(item.message[match].dropFirst())
        return format(template, number)
    }

    func status(_ value: String) -> String {
        text(value.replacingOccurrences(of: "_", with: " ").capitalized)
    }
}

struct LanguagePicker: View {
    @EnvironmentObject private var settings: AppSettings

    var body: some View {
        Picker(settings.text("language"), selection: $settings.language) {
            ForEach(AppLocale.allCases) { language in
                Text(language.title).tag(language)
            }
        }
        .pickerStyle(.menu)
    }
}
