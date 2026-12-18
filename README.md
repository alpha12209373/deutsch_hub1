# غربة – تطبيق تواصل للمهاجرين

تطبيق Flutter عربي للدردشة بين المستخدمين، مع تسجيل الدخول بحساب Google، ملفات شخصية، البحث باسم المستخدم، ومحادثات مباشرة محفوظة في Firestore.

## Firebase المرتبط
- Project ID: `learnigerman`
- Android package: `com.deutschakademie.app`
- إعداد Android موجود في `firebase/google-services.json`

تم استبدال واجهة ومصدر تطبيق تعلم الألمانية بواجهة غربة. مشروع Firebase نفسه لم يُحذف؛ التطبيق الآن يستخدمه لتسجيل الدخول وتخزين بيانات غربة.

## تفعيل الخدمات
1. في Firebase Console فعّل Google من Authentication → Sign-in method.
2. أنشئ/فعّل Firestore Database، ثم انشر `firebase/firestore.rules`.
3. فعّل Firebase Storage، ثم انشر `firebase/storage.rules`.
4. يجب أن تكون بصمة SHA-1 لشهادة توقيع APK مسجلة في إعدادات تطبيق Android داخل Firebase.

## بناء APK
افتح تبويب Actions وشغّل **Build Ghorba APK**. بعد انتهاء البناء نزّل artifact باسم `ghorba-release-apk`.

ملاحظة: أول بناء من GitHub يطبع SHA-1 وSHA-256 لشهادة APK في سجل Actions. إذا لم تطابق البصمة المسجلة في Firebase، أضف البصمة المطبوعة في Firebase وأعد تنزيل `google-services.json` ثم حدّث الملف في المستودع.
