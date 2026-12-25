import Foundation
import SwiftUI

/// The interface language. `.system` follows the user's preferred languages.
enum AppLanguage: String, CaseIterable, Identifiable {
    case system
    case english
    case arabic

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .system: return Localization.shared.string("language.system")
        case .english: return "English"
        case .arabic: return "العربية"
        }
    }

    /// Explicit language code, or nil for `.system`.
    var code: String? {
        switch self {
        case .system: return nil
        case .english: return "en"
        case .arabic: return "ar"
        }
    }
}

/// In-app localization: string tables for English and Arabic with instant
/// switching (no relaunch), plus the locale/layout direction the UI should use.
///
/// Deliberately hand-rolled rather than `.strings` bundles: the app builds
/// through both SPM and XcodeGen, and Swift tables keep the two languages
/// testable for key parity (see LocalizationTests).
final class Localization: ObservableObject {

    static let shared = Localization()
    static let storageKey = "miqat.language"

    @Published var language: AppLanguage {
        didSet {
            guard oldValue != language else { return }
            UserDefaults.standard.set(language.rawValue, forKey: Self.storageKey)
        }
    }

    private init() {
        if let stored = UserDefaults.standard.string(forKey: Self.storageKey),
           let restored = AppLanguage(rawValue: stored) {
            language = restored
        } else {
            language = .system
        }
    }

    /// "ar" / "en" after resolving `.system` against preferred languages.
    var effectiveCode: String {
        if let code = language.code { return code }
        return Locale.preferredLanguages.first?.hasPrefix("ar") == true ? "ar" : "en"
    }

    var isArabic: Bool { effectiveCode == "ar" }
    var isRTL: Bool { isArabic }

    var locale: Locale { Locale(identifier: effectiveCode) }

    var layoutDirection: LayoutDirection { isRTL ? .rightToLeft : .leftToRight }

    /// Lookup with optional format arguments: `string("next.prefix", "43m")`.
    func string(_ key: String, _ args: CVarArg...) -> String {
        let template = Self.tables[effectiveCode]?[key]
            ?? Self.tables["en"]?[key]
            ?? key
        guard !args.isEmpty else { return template }
        return String(format: template, locale: locale, arguments: args)
    }

    // MARK: - Tables

    /// Internal for the key-parity test — do not read directly; use `string(_:).
    static let tables: [String: [String: String]] = [
        "en": en,
        "ar": ar,
    ]

    private static let en: [String: String] = [
        // Prayers
        "prayer.fajr": "Fajr",
        "prayer.sunrise": "Shuruq",
        "prayer.dhuhr": "Dhuhr",
        "prayer.asr": "Asr",
        "prayer.maghrib": "Maghrib",
        "prayer.isha": "Isha",
        "prayer.duha": "Duha",
        "next.prefix": "in %@",

        // Onboarding
        "welcome.title": "Welcome to Miqat",
        "welcome.subtitle": "Pick your city to see today's prayer times and a live countdown. Everything works offline.",

        // Location
        "location.title": "Location",
        "location.back": "Back",
        "location.search": "City or country…",
        "location.offlineHint": "Offline search · %@ cities bundled",
        "location.noMatches": "No cities match “%@”",
        "location.detect": "Use My Location",
        "location.locating": "Locating…",
        "location.latitude": "Latitude",
        "location.longitude": "Longitude",
        "location.nameOptional": "Name (optional)",
        "location.useCoordinates": "Use These Coordinates",

        // Errors
        "error.latitude": "Latitude must be a number between -90 and 90.",
        "error.longitude": "Longitude must be a number between -180 and 180.",
        "error.network": "Network unavailable — Macs locate via Wi-Fi positioning, which needs an internet connection. Try again once you're online.",
        "error.denied": "Location access was denied — search for a city instead.",
        "error.deniedSettings": "Location access is denied — search for a city instead. You can change this in System Settings › Privacy & Security › Location Services.",

        // Settings
        "settings.language": "Language",
        "settings.method": "Method",
        "settings.asr": "Asr",
        "settings.login": "Start at Login",
        "settings.quit": "Quit Miqat",
        "settings.quit.confirm.title": "Quit Miqat?",
        "settings.quit.confirm.message": "Prayer times, the adhan and reminders stop until you open Miqat again.",
        "settings.quit.cancel": "Cancel",
        "language.system": "System",
        "nav.settings": "Settings",
        "settings.title": "Settings",
        "settings.section.calculation": "Calculation",
        "settings.section.appearance": "Menu Bar Appearance",
        "settings.section.general": "General",
        "settings.hijriOffset": "Hijri Date",
        "settings.offlineNote": "Miqat calculates prayer times 100% offline using local astronomical algorithms.",

        // Hero & Schedule
        "hero.nextPrayer": "Next Prayer",
        "prayer.passed": "Passed",

        // Menu bar themes
        "theme.icon": "Icon",
        "theme.countdown": "Countdown",
        "theme.labeled": "Labeled",

        // Madhab
        "madhab.shafi": "Shafi",
        "madhab.hanafi": "Hanafi",

        // Calculation methods
        "settings.method.automatic": "Automatic — %@",
        "method.muslimWorldLeague": "Muslim World League",
        "method.egyptian": "Egyptian General Authority",
        "method.karachi": "Karachi (Islamic Sciences)",
        "method.ummAlQura": "Umm al-Qura, Makkah",
        "method.dubai": "Dubai (UAE)",
        "method.qatar": "Qatar",
        "method.kuwait": "Kuwait",
        "method.moonsightingCommittee": "Moonsighting Committee",
        "method.singapore": "Singapore & Malaysia",
        "method.turkey": "Turkey (Diyanet)",
        "method.tehran": "Tehran",
        "method.northAmerica": "ISNA (North America)",

        // Tooltip
        "tooltip.base": "Miqat — prayer times",

        // Adhan
        "settings.section.adhan": "Adhan",
        "settings.adhan.master": "Adhan notifications",
        "adhan.preview.play": "Preview",
        "adhan.preview.stop": "Stop",
        "adhan.banners.denied": "Banners are turned off for Miqat — the adhan sound still plays. Allow banners in System Settings › Notifications.",
        "adhan.banners.openSettings": "Open Notification Settings",
        "adhan.notification.title": "It's time for %@",
        "adhan.notification.stop": "Stop Adhan",
        // Fajr-variant tracks render without any "Fajr" postfix — they only
        // ever appear in Fajr's picker, so the suffix would be noise.
        "adhan.track.makkah-fajr": "Al-Haram al-Makki",
        "adhan.track.madinah-fajr": "Al-Haram al-Madani",
        "adhan.track.abdulbasit-fajr": "Abdulbasit Abdussamad",
        "adhan.track.makkah": "Al-Haram al-Makki",
        "adhan.track.madinah": "Al-Haram al-Madani",
        "adhan.track.aqsa": "Al-Aqsa, Jerusalem",
        "adhan.track.alafasy": "Mishary Alafasy",
        "adhan.track.abdulbasit": "Abdulbasit Abdussamad",
        "adhan.track.zahrani": "Mansour Al-Zahrani",
        "adhan.track.turkey": "Mustafa Özcan (Turkey)",

        // Redesign
        "hero.tomorrow": "Tomorrow",
        "hero.accessibility": "Next prayer %@ at %@, in %@",
        "schedule.next": "Next prayer",
        "adhan.toggle.on": "Adhan on — click to mute",
        "adhan.toggle.off": "Adhan muted — click to turn on",
        "footer.localTime": "Times shown in %@ local time",
        "location.change": "Change location",
        "location.detect.subtitle": "Uses Wi-Fi positioning — needs internet",

        // Location modes
        "location.mode.search": "City",
        "location.mode.auto": "Automatic",
        "location.mode.coordinates": "Coordinates",
        "location.mode.accessibility": "How to set your location",
        "location.source.help": "How this location was set",
        "location.current.accessibility": "Current location: %@",
        "location.clear": "Clear search",
        "location.search.tip": "Search by city or country, in English or Arabic. Add a country to narrow it down — “Tripoli, Lebanon”.",
        "location.noMatches.hint": "Try the English or Arabic spelling, or a country name.",
        "location.auto.title": "Follow my Mac's location",
        "location.auto.on": "Automatic location is on",
        "location.auto.body": "Miqat finds where you are, and updates each time your Mac starts or wakes — prayer times follow you when you travel.",
        "location.auto.refresh": "Update Now",
        "location.auto.openSettings": "Open Location Settings…",
        "location.coordinates.tip": "Tip: paste “33.5138, 36.2765” from a maps app into Latitude to fill both.",
        "location.coordinates.preview": "%@ · %@",
        "location.name.placeholder": "Home",
        "settings.adhan.subtitle": "Sound and a banner at each prayer",
        "settings.hijriOffset.hint": "Adjust to match your local moon sighting",
        "settings.menubar.preview": "Preview",
        "settings.version": "Version %@",
        "settings.update.auto": "Check for updates",
        "settings.update.auto.subtitle": "Once a day, Miqat asks GitHub if a newer version exists (the button beside the version checks on demand)",
        "settings.update.check": "Check for updates",
        "settings.update.checking": "Checking for updates…",
        "settings.update.upToDate": "Miqat is up to date",
        "settings.update.available": "Update to %@",
        "settings.update.failed": "Couldn't check for updates",

        // Reminders
        "settings.section.reminders": "Reminders",
        "settings.reminders.master": "Prayer time reminders",
        "settings.reminders.subtitle": "A notification before each prayer's time ends",
        "settings.reminders.lead": "Remind before",
        "settings.reminders.lead.hint": "How many minutes before a prayer's time ends the reminder arrives",
        "settings.reminders.minutes": "min",
        "settings.reminders.anchor.fajr": "Ends at Shuruq",
        "settings.reminders.anchor.dhuhr": "Ends at Asr",
        "settings.reminders.anchor.asr": "Ends at Maghrib",
        "settings.reminders.anchor.maghrib": "Ends at Isha",
        "settings.reminders.anchor.isha": "Ends at Fajr",
        "settings.reminders.duha.note": "20 minutes before Dhuhr — fixed",
        "reminder.banners.denied": "Notifications are turned off for Miqat — reminders can't appear. Allow them in System Settings › Notifications.",
        "reminder.notification.title": "%1$@ ends in %2$@",
        "reminder.notification.deadline": "Ends at %@",
        "settings.iqama.countdown": "Time left until Iqama",
        "settings.iqama.countdown.subtitle": "Menu bar counts down to the iqama after each adhan",
        "iqama.label": "Iqama",
        "settings.iqama.reset": "Reset to defaults",
        "settings.iqama.open": "Iqama settings",
        "settings.iqama.title": "Iqama",
        "settings.iqama.section.gaps": "Time after the adhan",
        "settings.iqama.section.warning": "Low-time warning",
        "settings.iqama.warning.toggle": "Change the timer color",
        "settings.iqama.warning.subtitle": "Recolor the menu bar countdown when the iqama is near",
        "settings.iqama.warning.threshold": "When this much is left",
        "settings.iqama.warning.color": "Color",
        "settings.iqama.section.display": "Show the countdown in",
        "settings.iqama.display.menuBar": "Menu bar",
        "settings.iqama.display.liveActivity": "Live Activity",
        "settings.iqama.display.hint": "Appears once you open Miqat between the adhan and the iqama. Until then the menu bar counts down.",
        "settings.dev.section": "Developer",
        "settings.dev.offset": "Time offset",
        "settings.dev.offset.subtitle": "Minutes added to the current time, to test the iqama and adhan",
        "settings.dev.reset": "Reset",
    ]

    private static let ar: [String: String] = [
        // Prayers
        "prayer.fajr": "الفجر",
        "prayer.sunrise": "الشروق",
        "prayer.dhuhr": "الظهر",
        "prayer.asr": "العصر",
        "prayer.maghrib": "المغرب",
        "prayer.isha": "العشاء",
        "prayer.duha": "الضحى",
        "next.prefix": "بعد %@",

        // Onboarding
        "welcome.title": "مرحباً بك في مِيقَات",
        "welcome.subtitle": "اختر مدينتك لعرض مواقيت الصلاة اليومية والعدّ التنازلي. كل شيء يعمل دون اتصال بالإنترنت.",

        // Location
        "location.title": "الموقع",
        "location.back": "رجوع",
        "location.search": "مدينة أو دولة…",
        "location.offlineHint": "بحث دون اتصال · %@ مدينة",
        "location.noMatches": "لا توجد مدن مطابقة لـ «%@»",
        "location.detect": "استخدم موقعي",
        "location.locating": "جارٍ تحديد الموقع…",
        "location.latitude": "خط العرض",
        "location.longitude": "خط الطول",
        "location.nameOptional": "الاسم (اختياري)",
        "location.useCoordinates": "استخدم هذه الإحداثيات",

        // Errors
        "error.latitude": "خط العرض يجب أن يكون رقماً بين ‎-90‎ و 90.",
        "error.longitude": "خط الطول يجب أن يكون رقماً بين ‎-180‎ و 180.",
        "error.network": "لا يوجد اتصال بالإنترنت — تحدد أجهزة Mac موقعها عبر شبكات Wi-Fi ويتطلب ذلك اتصالاً بالإنترنت. أعد المحاولة عند الاتصال.",
        "error.denied": "تم رفض الوصول إلى الموقع — ابحث عن مدينة بدلاً من ذلك.",
        "error.deniedSettings": "تم رفض الوصول إلى الموقع — ابحث عن مدينة بدلاً من ذلك. يمكنك التغيير من إعدادات النظام › الخصوصية والأمان › خدمات الموقع.",

        // Settings
        "settings.language": "اللغة",
        "settings.method": "طريقة الحساب",
        "settings.asr": "العصر",
        "settings.login": "التشغيل عند تسجيل الدخول",
        "settings.quit": "إغلاق التطبيق",
        "settings.quit.confirm.title": "إغلاق مِيقَات؟",
        "settings.quit.confirm.message": "ستتوقف مواقيت الصلاة والأذان والتذكيرات حتى تفتح مِيقَات مرة أخرى.",
        "settings.quit.cancel": "إلغاء",
        "language.system": "حسب النظام",
        "nav.settings": "الإعدادات",
        "settings.title": "الإعدادات",
        "settings.section.calculation": "طريقة الحساب",
        "settings.section.appearance": "مظهر شريط القائمة",
        "settings.section.general": "عام",
        "settings.hijriOffset": "التاريخ الهجري",
        "settings.offlineNote": "يحسب مِيقَات مواقيت الصلاة دون اتصال بالإنترنت بنسبة 100٪ باستخدام خوارزميات فلكية محلية.",

        // Hero & Schedule
        "hero.nextPrayer": "الصلاة القادمة",
        "prayer.passed": "مضت",

        // Menu bar themes
        "theme.icon": "أيقونة",
        "theme.countdown": "عدّ تنازلي",
        "theme.labeled": "بالاسم",

        // Madhab
        "madhab.shafi": "شافعي",
        "madhab.hanafi": "حنفي",

        // Calculation methods
        "settings.method.automatic": "تلقائي — %@",
        "method.muslimWorldLeague": "رابطة العالم الإسلامي",
        "method.egyptian": "الهيئة المصرية العامة للمساحة",
        "method.karachi": "جامعة العلوم الإسلامية بكراتشي",
        "method.ummAlQura": "أم القرى، مكة المكرمة",
        "method.dubai": "دبي، الإمارات",
        "method.qatar": "قطر",
        "method.kuwait": "الكويت",
        "method.moonsightingCommittee": "لجنة رؤية الهلال",
        "method.singapore": "سنغافورة وماليزيا",
        "method.turkey": "تركيا (ديانت)",
        "method.tehran": "طهران",
        "method.northAmerica": "ISNA (أمريكا الشمالية)",

        // Tooltip
        "tooltip.base": "مِيقَات — مواقيت الصلاة",

        // Adhan
        "settings.section.adhan": "الأذان",
        "settings.adhan.master": "إشعارات الأذان",
        "adhan.preview.play": "معاينة",
        "adhan.preview.stop": "إيقاف",
        "adhan.banners.denied": "الإشعارات (البانرات) معطلة لمِيقَات — سيبقى صوت الأذان مسموعاً. فعّل الإشعارات من إعدادات النظام › الإشعارات.",
        "adhan.banners.openSettings": "افتح إعدادات الإشعارات",
        "adhan.notification.title": "حان وقت %@",
        "adhan.notification.stop": "إيقاف الأذان",
        "adhan.track.makkah-fajr": "الحرم المكي",
        "adhan.track.madinah-fajr": "الحرم المدني",
        "adhan.track.abdulbasit-fajr": "عبد الباسط عبد الصمد",
        "adhan.track.makkah": "الحرم المكي",
        "adhan.track.madinah": "الحرم المدني",
        "adhan.track.aqsa": "المسجد الأقصى، القدس",
        "adhan.track.alafasy": "مشاري راشد العفاسي",
        "adhan.track.abdulbasit": "عبد الباسط عبد الصمد",
        "adhan.track.zahrani": "منصور الزهراني",
        "adhan.track.turkey": "مصطفى أوزجان (تركيا)",

        // Redesign
        "hero.tomorrow": "غداً",
        "hero.accessibility": "الصلاة القادمة %@ عند %@، بعد %@",
        "schedule.next": "الصلاة القادمة",
        "adhan.toggle.on": "الأذان مفعّل — انقر للكتم",
        "adhan.toggle.off": "الأذان مكتوم — انقر للتفعيل",
        "footer.localTime": "الأوقات معروضة بالتوقيت المحلي لـ %@",
        "location.change": "تغيير الموقع",
        "location.detect.subtitle": "عبر شبكات Wi-Fi — يتطلب اتصالاً بالإنترنت",

        // Location modes
        "location.mode.search": "مدينة",
        "location.mode.auto": "تلقائي",
        "location.mode.coordinates": "إحداثيات",
        "location.mode.accessibility": "طريقة تحديد الموقع",
        "location.source.help": "طريقة تحديد هذا الموقع",
        "location.current.accessibility": "الموقع الحالي: %@",
        "location.clear": "مسح البحث",
        "location.search.tip": "ابحث باسم المدينة أو الدولة، بالعربية أو الإنجليزية. أضف الدولة لتضييق النتائج — «طرابلس، لبنان».",
        "location.noMatches.hint": "جرّب الكتابة بالإنجليزية أو العربية، أو اكتب اسم الدولة.",
        "location.auto.title": "اتبع موقع جهاز Mac",
        "location.auto.on": "الموقع التلقائي مفعّل",
        "location.auto.body": "يحدد ميقات موقعك ويحدّثه في كل مرة يبدأ فيها جهازك أو يستيقظ — فتتبعك أوقات الصلاة أينما سافرت.",
        "location.auto.refresh": "تحديث الآن",
        "location.auto.openSettings": "فتح إعدادات الموقع…",
        "location.coordinates.tip": "تلميح: الصق «33.5138, 36.2765» من تطبيق الخرائط في خانة خط العرض لتعبئة الخانتين.",
        "location.coordinates.preview": "%@ · %@",
        "location.name.placeholder": "المنزل",
        "settings.adhan.subtitle": "صوت وإشعار عند كل صلاة",
        "settings.hijriOffset.hint": "اضبطه ليطابق رؤية الهلال في بلدك",
        "settings.menubar.preview": "معاينة",
        "settings.version": "الإصدار %@",
        "settings.update.auto": "البحث عن تحديثات",
        "settings.update.auto.subtitle": "مرة يوميًا يسأل مِيقَات GitHub عن وجود إصدار أحدث",
        "settings.update.check": "تحقق من التحديثات",
        "settings.update.checking": "جارٍ البحث عن تحديثات…",
        "settings.update.upToDate": "مِيقَات محدّث",
        "settings.update.available": "تحديث إلى %@",
        "settings.update.failed": "تعذّر البحث عن تحديثات",

        // Reminders
        "settings.section.reminders": "التذكير",
        "settings.reminders.master": "تذكير قبل انتهاء الوقت",
        "settings.reminders.subtitle": "إشعار قبل انتهاء وقت كل صلاة",
        "settings.reminders.lead": "ذكّرني قبل",
        "settings.reminders.lead.hint": "بكم دقيقة قبل انتهاء وقت الصلاة يصل التذكير",
        "settings.reminders.minutes": "دقيقة",
        "settings.reminders.anchor.fajr": "ينتهي عند الشروق",
        "settings.reminders.anchor.dhuhr": "ينتهي عند العصر",
        "settings.reminders.anchor.asr": "ينتهي عند المغرب",
        "settings.reminders.anchor.maghrib": "ينتهي عند العشاء",
        "settings.reminders.anchor.isha": "ينتهي عند الفجر",
        "settings.reminders.duha.note": "قبل الظهر بعشرين دقيقة — ثابتة",
        "reminder.banners.denied": "الإشعارات معطلة لمِيقَات — لن تظهر التذكيرات. فعّلها من إعدادات النظام › الإشعارات.",
        "reminder.notification.title": "ينتهي وقت %1$@ بعد %2$@",
        "reminder.notification.deadline": "ينتهي عند %@",
        "settings.iqama.countdown": "الباقي للإقامة",
        "settings.iqama.countdown.subtitle": "يعرض شريط القائمة العدّ التنازلي للإقامة بعد كل أذان",
        "iqama.label": "الإقامة",
        "settings.iqama.reset": "استعادة الافتراضي",
        "settings.iqama.open": "إعدادات الإقامة",
        "settings.iqama.title": "الإقامة",
        "settings.iqama.section.gaps": "المدة بعد الأذان",
        "settings.iqama.section.warning": "تنبيه قرب الإقامة",
        "settings.iqama.warning.toggle": "تغيير لون المؤقّت",
        "settings.iqama.warning.subtitle": "تلوين العدّ التنازلي في شريط القائمة عند اقتراب الإقامة",
        "settings.iqama.warning.threshold": "عندما يتبقّى",
        "settings.iqama.warning.color": "اللون",
        "settings.iqama.section.display": "مكان العدّ التنازلي",
        "settings.iqama.display.menuBar": "شريط القائمة",
        "settings.iqama.display.liveActivity": "النشاط المباشر",
        "settings.iqama.display.hint": "يظهر عند فتح ميقات بين الأذان والإقامة، وحتى ذلك الحين يبقى العدّ في شريط القائمة.",
        "settings.dev.section": "المطوّر",
        "settings.dev.offset": "إزاحة الوقت",
        "settings.dev.offset.subtitle": "دقائق تُضاف إلى الوقت الحالي لاختبار الإقامة والأذان",
        "settings.dev.reset": "إعادة تعيين",
    ]
}
