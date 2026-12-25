# Images Directory - دليل الصور

## كيفية إضافة الصور للتطبيق

### 1. إضافة صورة لعقار معين

ضع الصورة في مجلد `assets/images/properties/` مع اسم فريد:

```
assets/images/properties/
├── apartment-dubai-marina.jpg
├── villa-abu-dhabi-yas.png
└── penthouse-sharjah-al-majaz.jpg
```

ثم استخدمها في الكود:

```dart
Property(
  id: '1',
  images: ['assets/images/properties/apartment-dubai-marina.jpg'],
  // ...
)
```

### 2. إضافة صورة تعريفية (Profile Picture)

ضع الصورة في مجلد `assets/images/profiles/`:

```
assets/images/profiles/
├── avatar-admin.png
├── avatar-default.png
└── user-placeholder.jpg
```

### 3. أيقونات التطبيق (Icons)

ضع الأيقونات في مجلد `assets/icons/`:

```
assets/icons/
├── logo.png          # شعار التطبيق
├── home.svg          # أيقونة الرئيسية
├── search.svg        # أيقونة البحث
└── settings.svg      # أيقونة الإعدادات
```

## أسماء الملفات المقترحة

- استخدم التسمية الإنجليزية لتجنب المشاكل
- تجنب المسافات في الأسماء
- استخدم `-` أو `_` كفاصل بين الكلمات

## ملاحظات مهمة

- الصور يتم تحميلها من الذاكرة (RAM) وليس من القرص مباشرة
- الصور الكبيرة جداً قد تؤثر على الأداء
- استخدم صيغ PNG للصور التي تحتاج شفافية، JPG للصور العادية
