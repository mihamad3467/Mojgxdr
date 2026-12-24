import Foundation

public struct MajorTweak: Identifiable, Codable, Equatable {
    public let id: String
    public var title: String
    public var subtitle: String
    public var category: String
    public var isEnabled: Bool
    public var requiresElevatedAccess: Bool
    public var note: String
}

public enum TweaksCatalog {
    public static let categories = [
        "الكل", "واجهة", "ثيمات", "أيقونات", "ودجات", "أتمتة", "ملفات", "ذكاء", "إنتاجية", "خصوصية", "تجريبية"
    ]

    public static let defaults: [MajorTweak] = [
        .init(id: "dark_override", title: "الوضع الداكن الإجباري", subtitle: "يثبّت التطبيق على النمط الداكن", category: "واجهة", isEnabled: true, requiresElevatedAccess: false, note: "فعّال داخل التطبيق"),
        .init(id: "keep_awake", title: "إبقاء الشاشة مضاءة", subtitle: "يمنع قفل الشاشة أثناء تحليل الملفات", category: "إنتاجية", isEnabled: false, requiresElevatedAccess: false, note: "UIApplication.isIdleTimerDisabled"),
        .init(id: "haptics", title: "الاهتزاز التفاعلي", subtitle: "استجابة لمسية عند التنقل والأزرار", category: "واجهة", isEnabled: true, requiresElevatedAccess: false, note: "UIImpactFeedbackGenerator"),
        .init(id: "reduce_glow", title: "وضع الأداء الهادئ", subtitle: "يخفف مؤثرات التوهج والزجاج لتوفير البطارية", category: "واجهة", isEnabled: false, requiresElevatedAccess: false, note: "فعّال داخل التطبيق"),
        .init(id: "faceid_lock", title: "قفل التطبيق بـ Face ID", subtitle: "حماية الإعدادات والمفاتيح بالبصمة", category: "خصوصية", isEnabled: false, requiresElevatedAccess: false, note: "LocalAuthentication"),
        .init(id: "privacy_blur", title: "تمويه الخصوصية بالخلفية", subtitle: "يخفي محتوى الشاشة في مبدّل التطبيقات", category: "خصوصية", isEnabled: true, requiresElevatedAccess: false, note: "scenePhase observer"),
        .init(id: "strict_json", title: "فحص JSON الصارم", subtitle: "يرفض الحزم والنسخ التالفة تلقائياً", category: "ملفات", isEnabled: true, requiresElevatedAccess: false, note: "JSONSerialization validation"),
        .init(id: "auto_log_history", title: "حفظ سجل الوكلاء محلياً", subtitle: "يحتفظ بآخر محادثات Gemini على جهازك", category: "ذكاء", isEnabled: true, requiresElevatedAccess: false, note: "UserDefaults local storage"),
        .init(id: "shortcut_guide", title: "تجهيز قوالب أيقونات الاختصارات", subtitle: "توجيه خطوة بخطوة لتغيير الأيقونات عبر Shortcuts", category: "أيقونات", isEnabled: true, requiresElevatedAccess: false, note: "آلية Apple الرسمية"),
        .init(id: "widget_sync", title: "مزامنة إعدادات الويدجت", subtitle: "يجهز ملف إعدادات WidgetKit للمشروع", category: "ودجات", isEnabled: true, requiresElevatedAccess: false, note: "يحتاج تفعيل Widget Extension"),
        .init(id: "auto_shortcuts", title: "تشغيل سريع للاختصارات", subtitle: "يفتح تطبيق الاختصارات بروابط URL الرسمية", category: "أتمتة", isEnabled: true, requiresElevatedAccess: false, note: "shortcuts:// URL scheme"),
        .init(id: "hide_system_labels", title: "إخفاء أسماء أيقونات النظام", subtitle: "تغيير SpringBoard على مستوى iOS", category: "تجريبية", isEnabled: false, requiresElevatedAccess: true, note: "غير متاح لتطبيق عادي بدون صلاحيات نظام")
    ]
}
