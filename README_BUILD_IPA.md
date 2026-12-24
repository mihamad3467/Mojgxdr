# MAJOR HACK PANEL — دليل بناء ملف IPA عبر Codemagic

## 1) لماذا لا يُبنى ملف `.ipa` داخل بيئة Linux مباشرة؟
بيئة التشغيل الحالية تعتمد نظام Linux ولا تحتوي على macOS أو Xcode SDK؛ لذلك تم تجهيز **المشروع الكامل + `project.yml` (XcodeGen) + `codemagic.yaml`** لتجميع ملف **`MAJOR_HACK_PANEL_unsigned.ipa`** تلقائياً على خادم Mac M2 في Codemagic.

## 2) خطوات البناء (3 خطوات)
1. أنشئ مستودعاً جديداً على GitHub (مثلاً `major-hack-panel`) وارفع محتويات هذا المجلد إليه (دون تعديل مستودع `major-xcode-mcp` أو Agent Z).
2. اربط المستودع في Codemagic (`https://codemagic.io/start/`) واختر Workflow باسم **`Build MAJOR HACK PANEL Unsigned IPA`**.
3. بعد اكتمال البناء، حمّل **`MAJOR_HACK_PANEL_unsigned.ipa`** من قسم Artifacts، ثم وقّعه وثبّته عبر **LiveContainer** أو شهادتك الحالية.

## 3) إعداد مفتاح Google Gemini API بأمان
* **لا تضع المفتاح داخل الكود أبداً.**
* افتح التطبيق ← **`Settings`** ← **`Google Gemini API`** ← ألصق المفتاح ليُحفظ داخل **iOS Keychain** (`kSecAttrAccessibleWhenUnlockedThisDeviceOnly`).
* اضغط **"التحقق من النماذج المتاحة من Google"** لجلب قائمة النماذج الفعلية من حسابك وتعيين النموذج المستقل لكل وكيل من الوكلاء الـ 20.
* **للإنتاج وتوزيع التطبيق على آخرين:** ضع المفتاح خلف **Backend Proxy** (مثل Cloudflare Worker مستقل).
