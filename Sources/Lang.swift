import Foundation

enum Lang: String, CaseIterable {
    case ar, fr, en

    var label: String {
        switch self {
        case .ar: return "العربية"
        case .fr: return "Français"
        case .en: return "English"
        }
    }

    var rtl: Bool { self == .ar }

    /// لغة الجهاز إن كانت عربية أو فرنسية أو إنجليزية، وإلا العربية
    static var deviceDefault: String {
        let code = String((Locale.preferredLanguages.first ?? "ar").prefix(2))
        return Lang(rawValue: code)?.rawValue ?? Lang.ar.rawValue
    }
}

struct Str {
    let appName: String
    let splashSize: Int
    let splashSub: String
    let tap: String
    let title: String
    let subtitle: String
    let maghribBtn: String
    let fajrBtn: String
    let choose: String
    let maghribTitle: String
    let fajrTitle: String
    let extra: (Int) -> String
    let ok: String
    let cancel: String
    let close: String
    let about: String
    let aboutText: String
    let version: String
    let minShort: String
}

func strings(_ l: Lang) -> Str {
    switch l {
    case .ar:
        return Str(
            appName: "المبيت بمنى",
            splashSize: 64,
            splashSub: "منى · مكة المكرمة",
            tap: "اضغط للدخول",
            title: "ساعة الدخول لمنى",
            subtitle: "لتحقيق واجب المبيت",
            maghribBtn: "أذان المغرب: ",
            fajrBtn: "أذان الفجر: ",
            choose: "اختر الساعة",
            maghribTitle: "أذان المغرب",
            fajrTitle: "أذان الفجر",
            extra: { "المدة المضافة: \($0) دقيقة" },
            ok: "موافق",
            cancel: "إلغاء",
            close: "إغلاق",
            about: "عن البرنامج",
            aboutText: "تطبيق «المبيت بمنى» أداة حسابية بسيطة تساعدك على معرفة ساعة الدخول إلى منى لتحقيق واجب المبيت.\n\n" +
                "كيف يعمل؟\n" +
                "1) اختر ساعة أذان المغرب (من 12 إلى 23).\n" +
                "2) اختر ساعة أذان الفجر (من 1 إلى 12).\n" +
                "3) اختر المدة المضافة بين 30 و60 دقيقة بتحريك المؤشر (تبدأ من 30 دقيقة).\n" +
                "4) يحسب التطبيق المدة بين أذان المغرب وأذان الفجر، ثم نصفها، ثم يضيف إليه المدة المختارة، ثم يطرح الناتج من ساعة الفجر.\n" +
                "5) تظهر النتيجة بالأحمر، وهي ساعة الدخول إلى منى وفق هذا الحساب.\n\n" +
                "الخصوصية: تُجرى كل الحسابات على جهازك، ولا يجمع التطبيق أي بيانات ولا يحتاج إلى الإنترنت.\n\n" +
                "تنبيه: هذا التطبيق وسيلة مساعدة حسابية فقط، وللأحكام الشرعية يُرجع إلى أهل العلم.",
            version: "الإصدار 1.0",
            minShort: "دقيقة"
        )
    case .fr:
        return Str(
            appName: "Nuitée à Mina",
            splashSize: 44,
            splashSub: "Mina · La Mecque",
            tap: "Touchez pour entrer",
            title: "Heure d'entrée à Mina",
            subtitle: "Pour accomplir le devoir de la nuitée",
            maghribBtn: "Adhan du Maghrib : ",
            fajrBtn: "Adhan du Fajr : ",
            choose: "Choisir",
            maghribTitle: "Adhan du Maghrib",
            fajrTitle: "Adhan du Fajr",
            extra: { "Durée ajoutée : \($0) min" },
            ok: "OK",
            cancel: "Annuler",
            close: "Fermer",
            about: "À propos",
            aboutText: "L'application « Nuitée à Mina » est un outil de calcul simple qui vous aide à connaître l'heure d'entrée à Mina pour accomplir le devoir de la nuitée.\n\n" +
                "Comment ça marche ?\n" +
                "1) Choisissez l'heure de l'adhan du Maghrib (de 12 à 23).\n" +
                "2) Choisissez l'heure de l'adhan du Fajr (de 1 à 12).\n" +
                "3) Choisissez la durée ajoutée entre 30 et 60 minutes avec le curseur (30 minutes au départ).\n" +
                "4) L'application calcule la durée entre le Maghrib et le Fajr, en prend la moitié, y ajoute la durée choisie, puis soustrait le total de l'heure du Fajr.\n" +
                "5) Le résultat s'affiche en rouge : c'est l'heure d'entrée à Mina selon ce calcul.\n\n" +
                "Confidentialité : tous les calculs sont faits sur votre appareil ; l'application ne collecte aucune donnée et n'a pas besoin d'internet.\n\n" +
                "Remarque : cette application n'est qu'une aide au calcul. Pour les avis religieux, référez-vous aux savants.",
            version: "Version 1.0",
            minShort: "min"
        )
    case .en:
        return Str(
            appName: "Overnight Stay in Mina",
            splashSize: 36,
            splashSub: "Mina · Makkah",
            tap: "Tap to enter",
            title: "Time to Enter Mina",
            subtitle: "To fulfil the duty of the overnight stay",
            maghribBtn: "Maghrib adhan: ",
            fajrBtn: "Fajr adhan: ",
            choose: "Select",
            maghribTitle: "Maghrib adhan",
            fajrTitle: "Fajr adhan",
            extra: { "Added duration: \($0) min" },
            ok: "OK",
            cancel: "Cancel",
            close: "Close",
            about: "About",
            aboutText: "\"Overnight Stay in Mina\" is a simple calculation tool that helps you find the time to enter Mina to fulfil the duty of the overnight stay.\n\n" +
                "How does it work?\n" +
                "1) Select the Maghrib adhan time (from 12 to 23).\n" +
                "2) Select the Fajr adhan time (from 1 to 12).\n" +
                "3) Choose the added duration between 30 and 60 minutes with the slider (it starts at 30 minutes).\n" +
                "4) The app calculates the time between Maghrib and Fajr, takes half of it, adds the chosen duration, then subtracts the total from the Fajr time.\n" +
                "5) The result is shown in red: it is the time to enter Mina according to this calculation.\n\n" +
                "Privacy: all calculations are done on your device; the app collects no data and does not need internet.\n\n" +
                "Note: this app is only a calculation aid. For religious rulings, please consult scholars.",
            version: "Version 1.0",
            minShort: "min"
        )
    }
}
