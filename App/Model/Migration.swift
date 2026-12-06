import Foundation

/// One-time migration from the previous Vikey bundle identifier to Vikey12.
enum Migration {
    private static let previousBundleIdentifier = "com.devuap.vikey"
    private static let currentBundleIdentifier = "com.vikey.monterey"
    private static let migrationMarker = "MigratedFromVikey12"

    /// Copy saved preferences without overwriting anything already saved by Vikey12.
    /// The old defaults domain is deliberately retained; macOS permissions and Login Items
    /// are identity-bound and must be configured again by the user.
    static func fromVikeyIfNeeded() {
        let defaults = UserDefaults.standard
        let current = defaults.persistentDomain(forName: currentBundleIdentifier) ?? [:]
        guard current[migrationMarker] == nil else { return }

        let old = defaults.persistentDomain(forName: previousBundleIdentifier) ?? [:]
        var merged = current
        let retiredKeys: Set<String> = [
            migrationMarker, "LaunchAtLoginLegacyEnabled",
            "CrashReportsAuto", "CrashReportsSeenUntil", "crashEndpoint",
            "TypingLogKeys", "TypingLogEnabled", "TypingLogStats"
        ]
        for (key, value) in old where !retiredKeys.contains(key) && merged[key] == nil {
            merged[key] = value
        }

        defaults.setPersistentDomain(merged, forName: currentBundleIdentifier)
        guard defaults.synchronize() else { return }

        let persisted = defaults.persistentDomain(forName: currentBundleIdentifier) ?? [:]
        for (key, value) in merged {
            guard let actual = persisted[key],
                  NSDictionary(dictionary: [key: value]).isEqual(to: [key: actual]) else { return }
        }

        defaults.set(true, forKey: migrationMarker)
        guard defaults.synchronize(), defaults.bool(forKey: migrationMarker) else {
            defaults.removeObject(forKey: migrationMarker)
            return
        }
    }

    /// First launch of Vikey12 on a Mac that used OpenKey: bring over settings and language memory.
    static func fromOpenKeyIfNeeded() {
        Preferences.register()
        let defaults = UserDefaults.standard
        telexStyleFromOpenKeyIfNeeded()
        clearInvalidEmojiHotkey()
        guard !defaults.bool(forKey: "MigratedFromOpenKey") else { return }
        defaults.set(true, forKey: "MigratedFromOpenKey")
        guard let old = UserDefaults(suiteName: "com.tuyenmai.openkey") else { return }
        let keys = ["InputMethod", PrefKey.spelling, PrefKey.restoreIfInvalid, PrefKey.modernOrthography, PrefKey.useMacro,
                    PrefKey.macroInEnglish, PrefKey.autoCapsMacro, PrefKey.smartSwitch, PrefKey.smartSwitchPerSite,
                    PrefKey.autoSwitch, PrefKey.hotkey, "macroData", "smartSwitchKey"]
        for key in keys {
            if let value = old.object(forKey: key) { defaults.set(value, forKey: key) }
        }
    }

    /// An emoji hotkey saved before the recorder's rules would eat typing or the switch: clear it.
    private static func clearInvalidEmojiHotkey() {
        let defaults = UserDefaults.standard
        let k = defaults.integer(forKey: PrefEmoji.hotkey)
        guard k != 0, k & 0x700 == 0 || Hotkey.sameKeys(k, defaults.integer(forKey: PrefKey.hotkey)) else { return }
        defaults.set(0, forKey: PrefEmoji.hotkey)
    }

    /// OpenKey's input type 2 / 3 were Simple Telex 1 / 2; a style already chosen in Vikey stays.
    private static func telexStyleFromOpenKeyIfNeeded() {
        let defaults = UserDefaults.standard
        guard !defaults.bool(forKey: "MigratedTelexStyle") else { return }
        let chosen = defaults.persistentDomain(forName: Bundle.main.bundleIdentifier ?? "")?[PrefKey.telexStyle] != nil
        if chosen { defaults.set(true, forKey: "MigratedTelexStyle"); return }
        guard let old = UserDefaults(suiteName: "com.tuyenmai.openkey"), let t = old.object(forKey: "InputType") as? Int else { return }
        if t == 2 || t == 3 { defaults.set(t - 1, forKey: PrefKey.telexStyle) }
        defaults.set(true, forKey: "MigratedTelexStyle")
    }
}
