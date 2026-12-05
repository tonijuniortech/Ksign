//
//  String+localized.swift
//  NimbleKit
//
//  Created by samara on 20.03.2025.
//

import Foundation
import SwiftUI

public enum AppLanguage: String, CaseIterable, Identifiable, Sendable {
	case ptBR = "pt-BR"
	case en = "en"
	
	public var id: String { rawValue }
	
	public var displayName: String {
		switch self {
		case .ptBR: return "Português (Brasil)"
		case .en: return "English"
		}
	}
	
	public var locale: Locale {
		Locale(identifier: rawValue)
	}
	
	public static let storageKey = "Ksign.appLanguage"
	
	public static var current: AppLanguage {
		if
			let saved = UserDefaults.standard.string(forKey: storageKey),
			let lang = AppLanguage(rawValue: saved)
		{
			return lang
		}
		return .ptBR
	}
	
	public static func apply(_ language: AppLanguage) {
		UserDefaults.standard.set(language.rawValue, forKey: storageKey)
		UserDefaults.standard.set([language.rawValue], forKey: "AppleLanguages")
	}
	
	public static func enforceDefaultAtStartup() {
		let active = current
		UserDefaults.standard.set(active.rawValue, forKey: storageKey)
		UserDefaults.standard.set([active.rawValue], forKey: "AppleLanguages")
	}
	
	public static var currentBundle: Bundle {
		let active = current
		let candidates: [String] = active == .ptBR
			? ["pt-BR", "pt_BR", "pt"]
			: ["en"]
		for code in candidates {
			if
				let path = Bundle.main.path(forResource: code, ofType: "lproj"),
				let bundle = Bundle(path: path)
			{
				return bundle
			}
		}
		return Bundle.main
	}
}

extension String {
	// from: https://github.com/NSAntoine/Antoine/blob/main/Antoine/Backend/Extensions/Foundation.swift#L43-L55
	// was given permission to use any code from antoine as I like - thank you Serena!~
	
	static public func localized(_ name: String) -> String {
		return AppLanguage.currentBundle.localizedString(forKey: name, value: nil, table: nil)
	}
	
	static public func localized(_ name: String, arguments: CVarArg...) -> String {
		let format = AppLanguage.currentBundle.localizedString(forKey: name, value: nil, table: nil)
		return String(format: format, locale: AppLanguage.current.locale, arguments: arguments)
	}
	/// Localizes the current string using the active app language bundle.
	///
	/// - Returns: The localized string.
	public func localized() -> String {
		return String.localized(self)
	}
}

extension LocalizedStringKey {
	static public func localized(_ key: String) -> LocalizedStringKey {
		return LocalizedStringKey(String.localized(key))
	}
}
