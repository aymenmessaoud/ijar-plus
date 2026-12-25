# دليل تشغيل واختبار تطبيق Housing App

## 📋 المتطلبات المسبقة للتشغيل

### على نظام Windows:
1. **Flutter SDK** >= 3.0.0
   - تحميل من https://flutter.dev/docs/get-started/install/windows
   
2. **Android Studio** أو **VS Code**
   - Android Studio: يحتوي على Flutter بUILT-IN
   - VS Code: تثبيت plugin Flutter

3. **Java JDK** 11 أو أعلى (ضروري لـ Flutter)

### التحقق من instalação:
```bash
flutter doctor
```

---

## 🚀 خطوات التشغيل

### الطريقة 1: تشغيل مباشرة

```bash
cd Z:\housing-app
flutter pub get
flutter run
```

### الطريقة 2: استخدام المحاكي (Android Emulator)

1. افتح Android Studio
2. Project → Open → اختر مجلد `Z:\housing-app`
3. Tools → Device Manager → أضف محاكي جديد
4. Run project من داخل Android Studio

---

## 📱 إضافة أجهزة في VS Code

في VS Code:
1. اذهب إلى View → Device Explorer (أو Terminal)
2. أدخل أمر: `flutter devices`
3. اختر الجهاز واضغط R

---

## ✅ قائمة فحص ما قبل التشغيل

قبل تشغيل التطبيق، تحقق من:

- [ ] ملف `pubspec.yaml` موجود ومكتمل
- [ ] مجلد `lib/` يحتوي على جميع الملفات
- [ ] مجلد `assets/images/properties` موجود
- [ ] لم يتم تثبيت المكتبات مسبقاً (`flutter pub get`)

---

## 🐛 حل المشاكل الشائعة

### مشكلة: "Could not find package 'sqflite'"
**الحل:**
```bash
flutter pub get
```

### مشكلة: "Error: No Flutter SDK"
**الحل:**
- تأكد من تثبيت Flutter في PATH
- أو استخدم Android Studio

### مشكلة: "Unable to locate Android SDK"
**الحل:**
- حمل Android SDK من موقع Google
- أضف PATH: `C:\Users\{username}\AppData\Local\Android\Sdk`

---

## 📂 هيكل الملفات للتشغيل

```
Z:\housing-app\
├── lib/                      # كود التطبيق الرئيسي
│   ├── models/              # نماذج البيانات (Property, User)
│   ├── screens/             # جميع الصفحات
│   ├── widgets/             # مكونات UI
│   ├── services/            # الخدمات (Database, Image, Data)
│   └── themes/              # الألوان والخطوط
├── assets/                  # الصور والأيقونات
│   ├── images/
│   │   ├── properties/     # صور العقارات
│   │   └── profiles/       # أزرار المستخدم
│   └── icons/               # أيقونات التطبيق
├── pubspec.yaml             # مكتبات المشروع
└── README.md                # دليل الاستخدام
```

---

## 🎯 الميزات القابلة للاختبار

بعد تشغيل التطبيق، جرب الميزات التالية:

1. ✅ **الصفحة الرئيسية**: عرض العقارات مع البحث والفلتر
2. ✅ **صفحة إضافة عقار**: رفع صور متعددة وتحديد الموقع والسعر
3. ✅ **تفاصيل العقار**: تصفح الصور في معرض (Gallery)
4. ✅ **صفحة الملف الشخصي**: اختيار الدور (admin/owner/tenant)
5. ✅ **الإعدادات**: تغيير الإعدادات والمظهر

---

## 📸 إضافة صور للتطبيق (اختياري)

### لإضافة صورة لعقار:

1. حمل صورة من الإنترنت أو ضع صورة محلية
2. انسخ الصورة إلى `assets/images/properties/`
3. استخدم الاسم في الكود:

```dart
Property(
  id: '1',
  images: ['assets/images/properties/apartment.jpg'],
  // ...
)
```

### صور مجانية للتجربة:

يمكنك استخدام مواقع مثل Unsplash أو Pexels للحصول على صور معمارية.

---

## 🔧 تطوير إضافي

لإضافة ميزات جديدة:

1. **إضافة نموذج بيانات جديد**: أنشئ ملف في `lib/models/`
2. **إضافة صفحة جديدة**: أنشئ ملف في `lib/screens/`
3. **إضافة مكون UI**: أنشئ في `lib/widgets/`
4. **إضافة خدمة جديدة**: أنشئ في `lib/services/`

---

## 📞 الدعم والمساعدة

إذا واجهت مشاكل:

1. تحقق من `flutter doctor` لإظهار المشاكل
2. انظر `context.md` لملخص التقدم
3. راجع ملفات README في المجلدات الفرعية

---

## ✅ جاهز للتشغيل!

مع تنفيذ هذه الخطوات، يكون التطبيق جاهزاً للتشغيل والتجربة. 

**ملاحظة**: التطبيق يعمل بشكل كامل على أي جهاز أندرويد (Simulator أو جهاز حقيقي).
