# غربة – تطبيق تواصل للمهاجرين

تطبيق Flutter عربي للدردشة بين المستخدمين، مع تسجيل الدخول بحساب Google، ملفات شخصية، البحث باسم المستخدم، ومحادثات مباشرة محفوظة في Firestore.

## Firebase المرتبط
- Project ID: `learnigerman`
- Android package: `com.deutschakademie.app`
- إعداد Android موجود في `firebase/google-services.json`

تم تجهيز كود غربة لاستخدام إعدادات Firebase المرفقة. مشروع Firebase نفسه لم يُحذف؛ بيانات غربة ستُخزّن ضمن المشروع نفسه، لذلك يجب عدم حذف بيانات المشروع من Firebase.

## تفعيل الخدمات
1. في Firebase Console فعّل Google من Authentication → Sign-in method.
2. أنشئ/فعّل Firestore Database، ثم انشر `firebase/firestore.rules`.
3. فعّل Firebase Storage، ثم انشر `firebase/storage.rules`.
4. يجب أن تكون بصمة SHA-1 لشهادة توقيع APK مسجلة في إعدادات تطبيق Android داخل Firebase.

## بناء APK
يُنشئ GitHub Actions مجلد Android ثم يبني APK. افتح تبويب Actions وانتظر نجاح مهمة **Build Ghorba APK**، ثم نزّل artifact باسم `ghorba-release-apk`. لم يتم تأكيد نجاح البناء أو عمل تسجيل Google حتى اجتياز الاختبار.

ملاحظة: أول بناء من GitHub يطبع SHA-1 وSHA-256 لشهادة APK في سجل Actions. إذا لم تطابق البصمة المسجلة في Firebase، أضف البصمة المطبوعة في Firebase وأعد تنزيل `google-services.json` ثم حدّث الملف في المستودع.
