# 🏋️ Fit-Boubaker Fitness

تطبيق إدارة النوادي الرياضية (أندرويد) مكتوب بلغة **Flutter**، مع واجهة عربية-فرنسية-إنجليزية، وتصميم احترافي فاتح (Glassmorphism) بلمسات نعناعية وفيروزية ومرجانية.

---

## 📲 تحميل النسخة

> ✅ **نسخة APK مبنية ومُرفقة بحالة الإصدار `v1.0.0` — جاهزة للتحميل مباشرة على هاتف Android:**

[![Download APK](https://img.shields.io/badge/Download-APK-00C896?style=for-the-badge&logo=googleplay)](https://github.com/Tamer7459/Fit-Boubaker-Fitness/releases/download/v1.0.4/Fit-Boubaker.Fitness.apk)

**رابط التحميل المباشر:**
```
https://github.com/Tamer7459/Fit-Boubaker-Fitness/releases/download/v1.0.4/Fit-Boubaker.Fitness.apk
```

> ✅ آخر إصدار منقول: **v1.0.4** — تم استعادة مفتاح Firebase API Prokey محلياً لحل مشكلة "API key not valid" عند تسجيل الدخول. الملفات `google-services.json` لم تعد تُرفع إلى GitHub (أُضيفت إلى `.gitignore`) للحفاظ على أمان مفتاحك.

> ⚠️ عند فتح ملف `.apk` على الهاتف: **Settings → Install unknown apps → Allow install from this source** (مطلوب لأمان Google).

---

## ✨ المميزات

### 📊 لوحة التحكم (Dashboard)
- بطاقة إيراد الشهرية الكبيرة بدرجة تقدم (Ring) وشريط أعمدة الإيرادات.
- 4 بطاقات إحصائية: الأعضاء النشطون، قريبون من الانتهاء، المنتهون، حضور اليوم.
- قوائم الأعضاء القريبين من الانتهاء + المتأخرين في الدفع + أعياد الميلاد + الحاضرون اليوم.

### 👥 إدارة الأعضاء
- البحث + فلاتر (النشطون، القريبون، المنتهون…).
- إضافة / تعديل / حذف الأعضاء.
- سحب يمين = تسجيل دفعة، سحب يسار = تجديد.
- صفحة التفاصيل: اتصال (اتصال) / واتساب / حضور / وزن / إيقاع الاشتراك + سجل الحضور.

### 📅 الحصص والحضور
- جدول الجلسات (الأحد / الثلاثاء / الخميس) — الجولة الأولى 7–8 مساءً والثانية 8–9 مساءً.
- تقويم مخصص (WesternCalendar) مع تحديد أيام الجلسة.
- شاشة "الحصة جارية" مع أزرار الحضور لكل فئة.

### 💰 الإيرادات
- بطاقة إيراد الشهر + إيراد اليوم + مخطط أعمدة + سجل الدفعات الأخيرة.

### 🔔 التنبيهات
- ملخّص سريع (قريب من الانتهاء، منتهي، متأخر، حاضر اليوم).
- أقسام مجمّعة بشكل منطقي.

### 🎨 التصميم (الإصدار الحالي)
- **الوضع الفاتح:** خلفية mint/نعناعية ناعمة + بطاقات بيضاء كبيرة رأسية، ظلال ناعمة، زجاجية.
- **الوضع الداكن:** كحلي ليلي عميق + بنفسجي/أزرق + لمسات سماوية ومرجانية.
- شريط تنقل عائم زجاجي مع زر نشط متدرّج.
- بطاقات GlassCard بزوايا 26px.

### 🔐 الأمان والبيانات
- Supabase (PostgreSQL) بصلاحيات RLS — مصدر وحيد للبيانات.
- Firebase Auth (بريد/كلمة + Google) + Supabase Third-Party Auth (Firebase ID Token).
- SQLite محلي (sqflite) ككاش + طابور كتابة + مزامنة تلقائية (Last-write-wins).
- قفل التطبيق بالبصمة/PIN.
- إشعارات FCM (Firebase) أو Supabase Edge Function.

---

## 🛠 التقنيات

- **Flutter 3.47+ / Dart 3.13+**
- **Supabase** (Postgres + Auth + Edge Functions + Storage)
- **Firebase** (Auth + Cloud Messaging)
- **google_sign_in** (تسجيل الدخول بجوجل)
- **sqflite** (كاش محلي)
- **flutter_local_notifications**, **workmanager**, **google_fonts**, **flutter_animate / press animations** (مخصص)

---

## ⚙️ الإعدادات المطلوبة (بيئة التطوير)

### 1) Supabase
1. أنشئ مشروعاً على [supabase.com](https://supabase.com).
2. شغّل الملفات SQL بالترتيب:
   - `supabase/schema.sql`
   - `supabase/seed.sql`
3. سجّل المستخدم (أدمن) من **Authentication → Users**.
4. من **Project Settings → API**:
   - `SUPABASE_URL`
   - `SUPABASE_KEY` (publishable key)

### 2) Firebase
1. أنشئ مشروع Firebase وأضف تطبيق `com.fitboubaker.gym`.
2. خذ الـ keys من إعدادات التطبيق.

### 3) Google Sign-In
1. Google Cloud Console → OAuth client ID (Android) بصمة SHA-1 الخاصة بمفتاح التصميم.
2. Supabase → Authentication → Providers → Google: ضع Client ID/Secret.

### 4) متغيرات البناء (Dart Define)
```bash
flutter build apk --release \
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co \
  --dart-define=SUPABASE_KEY=YOUR_KEY \
  --dart-define=FIREBASE_API_KEY=AIza... \
  --dart-define=FIREBASE_APP_ID=1:...:android:... \
  --dart-define=FIREBASE_MESSAGING_SENDER_ID=... \
  --dart-define=FIREBASE_PROJECT_ID=... \
  --dart-define=GOOGLE_SERVER_CLIENT_ID=...
```

---

## 📱 تثبيت APK على الهاتف

1. افتح الرابط أعلاه أو حمّل الملف مباشرة من صفحة **Releases**.
2. على الهاتف: **Settings → Apps → Install unknown apps → Flutter** (أو المتصفح).
3. افتح الملف وثبّت.

---

## 🏗️ بناء التطبيق

```bash
flutter pub get
flutter analyze --no-pub
flutter build apk --release \
  --dart-define=SUPABASE_URL=... \
  --dart-define=SUPABASE_KEY=... \
  --dart-define=FIREBASE_API_KEY=... \
  --dart-define=FIREBASE_APP_ID=... \
  --dart-define=FIREBASE_MESSAGING_SENDER_ID=... \
  --dart-define=FIREBASE_PROJECT_ID=... \
  --dart-define=GOOGLE_SERVER_CLIENT_ID=...
```

المخرجات: `build/app/outputs/flutter-apk/app-release.apk`

---

## 📁 هيكل المشروع

```
lib/
├── core/
│   ├── config.dart            # Supabase / Firebase / Google keys
│   ├── data/                  # Repository, LocalDb, models
│   ├── l10n/                  # SettingsController
│   ├── services/              # Background, Push, Lock, widget
│   ├── theme/                 # Colors + Theme
│   └── utils/
├── features/
│   ├── auth/                  # Login + AuthController
│   ├── home/                  # Dashboard
│   ├── members/               # CRUD + detail + actions
│   ├── sessions/              # Schedule + attendance
│   ├── revenue/               # Payments + chart
│   ├── alerts/                # Notifications list
│   └── shell/                 # Bottom navigation + settings
└── widgets/                   # GlassCard, AppBackground, MemberAvatar…
```

---

## 📌 ملاحظات

- الوضع الفاتح هو الافتراضي، والوضع الداكن متاح من الإعدادات.
- الأرقام والتواريخ تُظهر بأرقام لاتينية (Western numerals) مع أشهر عربية.
- البيانات تبقى محلية + سحابية مع مزامنة تلقائية.
- التوقيع الإنتاجي (Release keystore) مطلوب قبل النشر على Google Play.

---

**Fit-Boubaker Fitness — إدارة النوادي الرياضية بلمسة احترافية.** 💪
