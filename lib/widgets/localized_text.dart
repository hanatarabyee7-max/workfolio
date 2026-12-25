import 'package:flutter/material.dart';

String appString(BuildContext context, String value) {
  if (Localizations.localeOf(context).languageCode != 'ar') return value;
  return _arabic[value] ?? _dynamicArabic(value) ?? value;
}

String? _dynamicArabic(String value) {
  final repostText = RegExp(r'^Reposted (.+)’s post$').firstMatch(value);
  if (repostText != null) return 'أعدت نشر منشور ${repostText.group(1)}';
  final accountType = RegExp(r'^Account type: (.+)$').firstMatch(value);
  if (accountType != null) {
    final type = accountType.group(1)!;
    return 'نوع الحساب: ${_arabic[type] ?? type}';
  }
  final categories = RegExp(r'^Categories: (.+)$').firstMatch(value);
  if (categories != null) {
    final translated = categories
        .group(1)!
        .split(', ')
        .map((category) => _arabic[category] ?? category)
        .join('، ');
    return 'المجالات: $translated';
  }
  final hiringFor = RegExp(r'^Hiring for: (.+)$').firstMatch(value);
  if (hiringFor != null) {
    return 'التوظيف من أجل: ${_arabic[hiringFor.group(1)] ?? hiringFor.group(1)}';
  }
  final fileCount = RegExp(
    r'^(\d+) verification files selected\.$',
  ).firstMatch(value);
  if (fileCount != null) {
    return 'تم اختيار ${fileCount.group(1)} مستندات للتحقق.';
  }
  final greeting = RegExp(r'^Good morning, (.+) 👋$').firstMatch(value);
  if (greeting != null) return 'صباح الخير، ${greeting.group(1)} 👋';
  final date = RegExp(r'^Response date · (.+)$').firstMatch(value);
  if (date != null) return 'تاريخ الرد · ${date.group(1)}';
  final category = RegExp(r'^Category · (.+)$').firstMatch(value);
  if (category != null) return 'الفئة · ${category.group(1)}';
  final submitted = RegExp(r'^Submitted · (.+)$').firstMatch(value);
  if (submitted != null) return 'تاريخ الإرسال · ${submitted.group(1)}';
  final profile = RegExp(r'^(.+)\s*·\s*(.+)$').firstMatch(value);
  if (profile != null && _arabic.containsKey(profile.group(1))) {
    return '${_arabic[profile.group(1)]} · ${_arabic[profile.group(2)] ?? profile.group(2)}';
  }
  if (value.startsWith('You are about to apply for ')) {
    final jobTitle = value
        .substring('You are about to apply for '.length)
        .replaceFirst(RegExp(r'\.$'), '');
    return 'أنت على وشك التقديم على ${_arabic[jobTitle] ?? jobTitle}.';
  }
  final replying = RegExp(r'^Replying to (.+)$').firstMatch(value);
  if (replying != null) return 'الرد على ${replying.group(1)}';
  final reply = RegExp(
    r'^replied to (.+)’s comment on (.+)’s post: “(.+)”$',
  ).firstMatch(value);
  if (reply != null) {
    return 'رد على تعليق ${reply.group(1)} في منشور ${reply.group(2)}: «${reply.group(3)}»';
  }
  final comment = RegExp(
    r'^commented on (.+)’s post: “(.+)”$',
  ).firstMatch(value);
  if (comment != null) {
    return 'علّق على منشور ${comment.group(1)}: «${comment.group(2)}»';
  }
  final reacted = RegExp(
    r'^reacted with (Like|Love|Appreciate|Laugh) to a comment on (.+)’s post\.$',
  ).firstMatch(value);
  if (reacted != null) {
    return 'تفاعل بـ${_arabic[reacted.group(1)]} مع تعليق على منشور ${reacted.group(2)}.';
  }
  final postLike = RegExp(r'^liked (.+)’s post\.$').firstMatch(value);
  if (postLike != null) {
    return 'أعجب بمنشور ${_arabic[postLike.group(1)] ?? postLike.group(1)}.';
  }
  final repost = RegExp(r'^reposted (.+)’s post\.$').firstMatch(value);
  if (repost != null) {
    return 'أعاد نشر منشور ${_arabic[repost.group(1)] ?? repost.group(1)}.';
  }
  final startedFollowing = RegExp(
    r'^started following (.+)\.$',
  ).firstMatch(value);
  if (startedFollowing != null) {
    return 'بدأ بمتابعة ${_arabic[startedFollowing.group(1)] ?? startedFollowing.group(1)}.';
  }
  if (value.startsWith('liked ')) return 'أعجب بـ${value.substring(6)}';
  if (value.startsWith('reposted ')) return 'أعاد نشر ${value.substring(9)}';
  if (value.startsWith('started following ')) {
    return 'بدأ بمتابعة ${value.substring(18)}';
  }
  if (value.startsWith('There are no recommended freelancers in ')) {
    return 'لا يوجد مستقلون مقترحون في ${value.substring(39).replaceFirst(' right now.', ' حاليًا.')}';
  }
  if (value.startsWith('Tools: ')) return 'الأدوات: ${value.substring(7)}';
  final comments = RegExp(r'^(\d+) comments$').firstMatch(value);
  if (comments != null) return '${comments.group(1)} تعليق';
  final minutes = RegExp(r'^(\d+)m$').firstMatch(value);
  if (minutes != null) return '${minutes.group(1)} د';
  final hours = RegExp(r'^(\d+)h$').firstMatch(value);
  if (hours != null) return '${hours.group(1)} س';
  final days = RegExp(r'^(\d+)d$').firstMatch(value);
  if (days != null) return '${days.group(1)} ي';
  final enterField = RegExp(r'^Please enter (.+)$').firstMatch(value);
  if (enterField != null) {
    return 'يرجى إدخال ${_arabic[enterField.group(1)] ?? enterField.group(1)}';
  }
  final freelancerCount = RegExp(r'^(\d+) found$').firstMatch(value);
  if (freelancerCount != null) {
    return 'تم العثور على ${freelancerCount.group(1)}';
  }
  if (value.startsWith('Showing freelancers in ')) {
    final specialty = value
        .substring('Showing freelancers in '.length)
        .replaceFirst('.', '');
    return 'عرض مستقلين في ${_arabic[specialty] ?? specialty}.';
  }
  final skill = RegExp(
    r'^This skill is part of (.+)’s professional profile\.$',
  ).firstMatch(value);
  if (skill != null) {
    return 'هذه المهارة جزء من الملف المهني لـ${skill.group(1)}.';
  }
  return null;
}

const Map<String, String> _arabic = {
  'Allow photo access': 'السماح بالوصول للصور',
  'Workfolio can access only the photo you choose, not your entire photo library.': 'يستطيع Workfolio الوصول فقط إلى الصورة التي تختارها، وليس إلى مكتبة صورك بالكامل.',
  'Allow camera access': 'السماح بالوصول للكاميرا',
  'Workfolio needs access to your camera to take a photo.': 'يحتاج Workfolio إلى الكاميرا لالتقاط صورة.',
  'Don\'t allow': 'عدم السماح',
  'Allow once': 'السماح مرة واحدة',
  'Allow while using the website': 'السماح أثناء استخدام الموقع',
  'Get alerts for messages, opportunities and account updates.': 'استقبل تنبيهات الرسائل والفرص وتحديثات الحساب.',
  'Not now': 'ليس الآن',
  'Allow': 'سماح',
  'Requesting access…': 'جاري طلب الإذن…',
  'Add cover': 'إضافة غلاف',
  'Change cover': 'تغيير الغلاف',
  'Add photo': 'إضافة صورة',
  'Change photo': 'تغيير الصورة',
  'Change file': 'تغيير الملف',
  'Profile photo': 'صورة الملف الشخصي',
  'Image • Up to 2 MB': 'صورة • حتى ٢ ميجابايت',
  'File • Up to 2 MB': 'ملف • حتى ٢ ميجابايت',
  'Choose a valid image up to 2 MB.': 'اختر صورة صالحة بحجم لا يتجاوز ٢ ميجابايت.',
  'Choose a non-empty file under 2 MB.': 'اختر ملفًا غير فارغ بحجم أقل من ٢ ميجابايت.',
  'Could not open the media picker. Try again.': 'تعذر فتح اختيار الوسائط. حاول مجددًا.',
  'Enter a project title and select an attachment.': 'أدخل عنوان المشروع واختر مرفقًا.',
  'Choose photo source': 'اختيار مصدر الصورة',
  'Choose from photos': 'اختيار من الصور',
  'Take photo': 'التقاط صورة',
  'Open camera': 'فتح الكاميرا',
  'Retake photo': 'إعادة التصوير',
  'Capture the front of your ID': 'صوّر الوجه الأمامي للبطاقة',
  'Capture the back of your ID': 'صوّر الوجه الخلفي للبطاقة',
  'Capture your selfie': 'التقط صورة لوجهك',
  'Keep the entire card inside the outline, with no glare or blur. Capture the requested side.': 'ضع البطاقة بالكامل داخل الإطار بدون انعكاس أو اهتزاز، وصوّر الوجه المطلوب.',
  'Face the camera with even lighting. Your identity will be reviewed before you can post.': 'انظر إلى الكاميرا مع إضاءة مناسبة. سيتم مراجعة هويتك قبل السماح بالنشر.',
  'Preview mode — use sample images only. No identity documents are uploaded.': 'وضع المعاينة — استخدم صوراً تجريبية فقط. لن يتم رفع أي مستندات هوية.',
  'Continue to Workfolio': 'متابعة إلى Workfolio',
  'Your documents have been submitted for review. You can use your account while we verify your identity. Posting unlocks after approval.': 'تم إرسال مستنداتك للمراجعة. يمكنك استخدام حسابك أثناء التحقق من هويتك. يتاح النشر بعد الموافقة.',
  'Start identity verification': 'بدء التحقق من الهوية',
  'Resubmit verification': 'إعادة إرسال طلب التحقق',
  'Refresh status': 'تحديث الحالة',
  'All three photos are required.': 'الصور الثلاث مطلوبة.',
  'Retake a clear photo under 5 MB.': 'أعد التقاط صورة واضحة بحجم أقل من ٥ ميجابايت.',
  'Stay up to date': 'ابقَ على اطلاع',
  'Enable notifications for messages, opportunities and verification updates.': 'فعّل الإشعارات للرسائل والفرص وتحديثات التحقق.',
  'Enable notifications': 'تفعيل الإشعارات',
  'Enable browser notifications': 'تفعيل إشعارات المتصفح',
  'Maybe later': 'ربما لاحقاً',
  'Browser access allowed. Push delivery will be available after backend integration.': 'تم السماح لإشعارات المتصفح. سيعمل إرسال الإشعارات بعد ربط الخادم.',
  'Notifications are blocked. Change access in your browser settings.': 'الإشعارات محظورة. غيّر الإذن من إعدادات المتصفح.',
  'This browser does not support notifications. On iOS, add Workfolio to your Home Screen.': 'المتصفح لا يدعم الإشعارات. على iOS أضف Workfolio إلى الشاشة الرئيسية.',
  'Replace photo': 'استبدال الصورة',
  'Replace file': 'استبدال الملف',
  'Remove attachment': 'حذف المرفق',
  'Remove attachment?': 'حذف المرفق؟',
  'Attachment replaced.': 'تم استبدال المرفق.',
  'Upload cover photo': 'رفع صورة الغلاف',
  'Replace cover photo': 'استبدال صورة الغلاف',
  'Remove cover': 'حذف الغلاف',
  'Replace profile photo': 'استبدال صورة الحساب',
  'Remove profile photo': 'حذف صورة الحساب',
  'Choose a photo under 2 MB.': 'اختر صورة بحجم أقل من ٢ ميجابايت.',
  'Step 1 of 3': 'الخطوة ١ من ٣',
  'Step 2 of 3': 'الخطوة ٢ من ٣',
  'Step 3 of 3': 'الخطوة ٣ من ٣',

  'Blocked users': 'المستخدمون المحظورون',
  'People you blocked': 'الأشخاص الذين حظرتهم',
  'Saved talent': 'المواهب المحفوظة',
  'Profiles you saved': 'الملفات التي حفظتها',
  'Saved posts': 'المنشورات المحفوظة',
  'Posts you saved': 'المنشورات التي حفظتها',
  'Local preview — changes are saved on this device only.': 'نسخة تجريبية محلية — تُحفظ التعديلات على هذا الجهاز فقط.',
  'You have not blocked anyone.': 'لم تحظر أي شخص.',
  'No saved talent yet.': 'لا توجد مواهب محفوظة بعد.',
  'No saved posts yet.': 'لا توجد منشورات محفوظة بعد.',
  'Unblock': 'إلغاء الحظر',
  'Block': 'حظر',
  'Saved': 'تم الحفظ',
  'Remove saved talent': 'إزالة الموهبة من المحفوظات',
  'Block user?': 'حظر المستخدم؟',
  'This hides the user in the local preview only. Live blocking requires the backend.': 'يخفي هذا المستخدم في النسخة التجريبية المحلية فقط. الحظر الفعلي يتطلب الخادم.',
  'This user is blocked in the local preview.': 'هذا المستخدم محظور في النسخة التجريبية المحلية.',
  'Unblock this user before sending a message.': 'ألغِ حظر المستخدم قبل إرسال رسالة.',

  'Feed': 'الرئيسية',
  'Home': 'الرئيسية',
  'Jobs': 'الوظائف',
  'Hire': 'وظّف',
  'Hire talent': 'ابحث عن مواهب',
  'Select legal documents': 'اختر المستندات القانونية',
  'Official offer draft': 'مسودة عرض رسمي',
  'Professional information': 'المعلومات المهنية',
  'Annual company subscription': 'الاشتراك السنوي للشركات',
  'Disputes': 'النزاعات',
  'Payments': 'المدفوعات',
  'Applications': 'الطلبات',
  'Official offers': 'العروض الرسمية',
  'Active projects': 'المشروعات النشطة',
  'Project workspace': 'مساحة إدارة المشاريع',
  'Projects': 'المشاريع',
  'Companies': 'الشركات',
  'Professionals': 'المحترفون',
  'Search & discovery': 'البحث والاستكشاف',
  'Job vacancies': 'وظائف شاغرة',
  'Suspended': 'موقوف',
  'Rejected': 'مرفوض',
  'Approved': 'تمت الموافقة',
  'Pending Review': 'قيد المراجعة',
  'Not Verified': 'غير موثق',
  'Continue to verification': 'متابعة التحقق',
  'Education': 'التعليم',
  'Experience': 'الخبرة',
  'Professional links': 'روابط مهنية',
  'Bio / About me': 'نبذة عني',
  'Repeat your password': 'أعد كتابة كلمة المرور',
  'Complete your profile': 'أكمل ملفك الشخصي',
  'Download file': 'تحميل الملف',
  'Choose file': 'اختر ملف',
  'Choose photo': 'اختر صورة',
  'Upload media': 'رفع وسائط',
  'Files': 'ملفات',
  'Photos': 'صور',
  'Media / Portfolio': 'الأعمال والوسائط',
  'Website URL': 'رابط الموقع',
  'Website name': 'اسم الموقع',
  'Other website': 'موقع آخر',
  'Select website': 'اختر الموقع',
  'Add custom skill': 'أضف مهارة',
  'Search skills': 'ابحث عن المهارات',
  'Select major': 'اختر التخصص',
  'Major / field of study': 'التخصص الدراسي',
  'University': 'الجامعة',
  'Egyptian universities': 'الجامعات المصرية',
  'Select governorate': 'اختر المحافظة',
  'Select country': 'اختر الدولة',
  'Country code': 'كود الدولة',
  'No payment provider is connected. No money will be charged.':
      'مزود الدفع غير متصل. لن يتم خصم أي أموال.',
  'Legal company verification must be approved before payment.':
      'يجب الموافقة على توثيق الشركة قبل الدفع.',
  'Payment is available only after an official offer is accepted by the client.':
      'الدفع متاح فقط بعد قبول العميل للعرض الرسمي.',
  'Complete the highlighted field to continue.': 'كمّل الخانة المحددة عشان تتابع.',
  'Select both categories of company documents.': 'اختار المستندات المطلوبة في القسمين.',
  'Select an account type': 'اختار نوع الحساب',
  'Enter a valid phone number': 'اكتب رقم تليفون صحيح',
  'Enter a valid Egyptian phone number': 'اكتب رقم تليفون مصري صحيح',
  'Enter a valid business email.': 'اكتب بريد إلكتروني صحيح للشركة.',
  'Legal approval required': 'الموافقة القانونية مطلوبة',
  'Spending overview': 'ملخص الإنفاق',
  'Earnings overview': 'ملخص الأرباح',
  'Protected project payment': 'دفع المشروع المحمي',
  'Sponsored job advertisements': 'إعلانات الوظائف الممولة',
  'View subscription plan': 'عرض الاشتراك',
  'Transaction history': 'سجل المعاملات',
  'Official offer drafts': 'مسودات العروض الرسمية',
  'Save & review payment': 'حفظ ومراجعة الدفع',
  'Project payment previews': 'معاينة مدفوعات المشاريع',
  'Agreed project fee': 'أجر المشروع المتفق عليه',
  'Payment processing charges': 'رسوم معالجة الدفع',
  'Payment preview · no charge': 'معاينة الدفع · بدون خصم',
  'Review checkout': 'مراجعة الدفع',
  'Payment center': 'مركز المدفوعات',
  'Confirm payment': 'تأكيد الدفع',
  'Bank transfer': 'تحويل بنكي',
  'Mobile wallet': 'محفظة إلكترونية',
  'Credit / debit card': 'بطاقة ائتمان / خصم',
  'Payment method': 'طريقة الدفع',
  'Order summary': 'ملخص الطلب',
  'Secure checkout': 'الدفع الآمن',
  'Checkout': 'إتمام الدفع',
  'Send reply': 'إرسال الرد',
  'Cancel reply': 'إلغاء الرد',
  'Write a reply...': 'اكتب ردًا...',
  'Reply': 'رد',
  'Annual subscription · 1 year': 'اشتراك سنوي · سنة واحدة',
  'Awaiting provider quote': 'في انتظار تسعير مزود الدفع',
  'Processing fees': 'رسوم المعالجة',
  'Pay with your Google wallet': 'الدفع بمحفظة Google',
  'Pay with your Apple wallet': 'الدفع بمحفظة Apple',
  'Transfer from your bank': 'تحويل من حسابك البنكي',
  'Hosted payment gateway': 'بوابة دفع إلكترونية',
  'Payment options': 'خيارات الدفع',
  'Choose payment method': 'اختر طريقة الدفع',
  'Recently posted opportunities': 'الفرص المنشورة حديثًا',
  'Only verified Hirer accounts can post opportunities.':
      'يمكن لحسابات أصحاب العمل الموثقة فقط نشر الفرص.',
  'Enter a valid price to enable publishing.':
      'أدخل سعرًا صحيحًا لتفعيل النشر.',
  'Salary period': 'فترة الراتب',
  'Salary (EGP) · Required': 'الراتب (جنيه مصري) · مطلوب',
  'Publish opportunity': 'نشر الفرصة',
  'Verify to post': 'وثّق حسابك للنشر',
  'Post an opportunity': 'انشر فرصة',
  'Project team matching': 'ترشيح فريق المشروع',
  'Talent recommendations': 'ترشيحات المواهب',
  'Recruitment pipeline': 'مراحل التوظيف',
  'Company website': 'موقع الشركة',
  'About the company': 'نبذة عن الشركة',
  'Company industry': 'مجال الشركة',
  'Legal documentation': 'المستندات القانونية',
  'Company logo': 'شعار الشركة',
  'Subscription active': 'الاشتراك نشط',
  'Weekly limit reached': 'تم الوصول للحد الأسبوعي',
  'Check review / payment status': 'تحقق من حالة المراجعة والدفع',
  'Opening Workfolio…': 'جاري فتح Workfolio…',
  'Your profile is saved. Try opening Workfolio again.': 'تم حفظ ملفك الشخصي. حاول فتح Workfolio مرة أخرى.',
  'Continue to terms & conditions': 'متابعة الشروط والأحكام',
  'Complete your company application': 'أكمل طلب الشركة',
  'Review is done': 'تمت المراجعة',
  'Account under review': 'الحساب قيد المراجعة',
  'Explore': 'استكشاف',
  'Messages': 'الرسائل',
  'Consult': 'استشارات',
  'Consultations': 'الاستشارات',
  'Settings': 'الإعدادات',
  'Notifications': 'الإشعارات',
  'My profile': 'ملفي الشخصي',
  'Search Workfolio': 'ابحث في ووركفوليو',
  'Search people, roles, skills...': 'ابحث عن أشخاص أو وظائف أو مهارات...',
  'Search people, jobs, skills...': 'ابحث عن أشخاص أو وظائف أو مهارات...',
  'Search messages': 'ابحث في الرسائل',
  'Friday, October 23, 2026': 'الجمعة، ٢٣ أكتوبر ٢٠٢٦',
  'Pick up where your next great collaboration starts.':
      'تابع من حيث يبدأ تعاونك القادم.',
  'Typically replies within a few hours': 'عادةً ما يرد خلال بضع ساعات',
  'Write a message...': 'اكتب رسالة...',
  'Write a comment...': 'اكتب تعليقًا...',
  'Comments': 'التعليقات',
  'Close comments': 'إغلاق التعليقات',
  'Add comment': 'إضافة تعليق',
  'React to comment': 'تفاعل مع التعليق',
  'Like': 'إعجاب',
  'Love': 'أحببته',
  'Appreciate': 'أقدّره',
  'Laugh': 'أضحكني',
  'Follow': 'متابعة',
  'Following': 'تتابعه',
  'Mark all read': 'تحديد الكل كمقروء',
  'You’re all caught up.': 'لا توجد إشعارات جديدة.',
  'Likes, reposts, comments, reactions, follows, and more.':
      'الإعجابات وإعادة النشر والتعليقات والتفاعلات والمتابعات والمزيد.',
  'New consultation': 'استشارة جديدة',
  'My consultations': 'استشاراتي',
  'Team response': 'رد الفريق',
  'Response date': 'تاريخ الرد',
  'Write a response': 'اكتب ردًا',
  'Submit response': 'إرسال الرد',
  'Submit request': 'إرسال الطلب',
  'Answered': 'تم الرد',
  'Subject': 'الموضوع',
  'Category': 'الفئة',
  'Original question': 'السؤال الأصلي',
  'Submission date': 'تاريخ الإرسال',
  'Current status': 'الحالة الحالية',
  'Attachment': 'مرفق',
  'Attach a file': 'إرفاق ملف',
  'Cancel': 'إلغاء',
  'Submit': 'إرسال',
  'Verify your identity before applying for opportunities.':
      'وثّق هويتك قبل التقديم على الفرص.',
  'Verification is pending. Applications unlock after approval.':
      'التحقق قيد المراجعة. يُتاح التقديم بعد الموافقة.',
  'Verify your identity before creating a post.': 'وثّق هويتك قبل إنشاء منشور.',
  'Verify your identity to post': 'وثّق هويتك للنشر',
  'Create a post': 'إنشاء منشور',
  'What would you like to share?': 'ماذا تود أن تشارك؟',
  'Post': 'نشر',
  'Copy post': 'نسخ المنشور',
  'Delete post': 'حذف المنشور',
  'Copy post link': 'نسخ رابط المنشور',
  'Report post': 'الإبلاغ عن المنشور',
  'Explore talent': 'استكشف المواهب',
  'Explore jobs': 'استكشف الوظائف',
  'See all talent →': 'عرض كل المواهب ←',
  'Project opportunity': 'فرصة مشروع',
  'I’m interested': 'أنا مهتم',
  'Interested': 'مهتم',
  'Brand identity': 'هوية العلامة التجارية',
  'Remote': 'عن بُعد',
  'Freelance': 'عمل حر',
  'Available': 'متاح',
  'Available now': 'متاح الآن',
  'Available for freelance': 'متاح للعمل الحر',
  'Open to projects': 'متاح للمشاريع',
  'Full time': 'دوام كامل',
  'Part time': 'دوام جزئي',
  'Contract': 'تعاقد',
  'Project based': 'حسب المشروع',
  'Hybrid': 'هجين',
  'On-site': 'من مقر العمل',
  'Cairo · Hybrid': 'القاهرة · هجين',
  'Remote · Egypt': 'عن بُعد · مصر',
  'Cairo · On-site': 'القاهرة · من مقر العمل',
  'Back to talent': 'العودة إلى المواهب',
  'About': 'نبذة',
  'Skills': 'المهارات',
  'Selected work': 'أعمال مختارة',
  'Message': 'مراسلة',
  'Save': 'حفظ',
  'Share': 'مشاركة',
  'Edit profile': 'تعديل الملف الشخصي',
  'Portfolio': 'معرض الأعمال',
  'Recommended for you': 'مقترح لك',
  'Browse by specialty': 'تصفّح حسب التخصص',
  'Graphic design': 'تصميم جرافيك',
  'UI / UX design': 'تصميم واجهات وتجربة المستخدم',
  'Illustration': 'رسم توضيحي',
  'Motion design': 'تصميم حركي',
  'Photography': 'تصوير فوتوغرافي',
  'Writing': 'كتابة',
  'All': 'الكل',
  'Choose a category': 'اختر فئة',
  'Product Designer': 'مصمم منتجات',
  'Visual Designer': 'مصمم بصري',
  'Junior UX Designer': 'مصمم تجربة مستخدم مبتدئ',
  'UI/UX Designer': 'مصمم واجهات وتجربة مستخدم',
  'Motion Designer': 'مصمم موشن',
  'Illustrator': 'رسام توضيحي',
  'Brand Designer': 'مصمم هوية تجارية',
  'Product designer': 'مصمم منتجات',
  '15k–22k EGP': '١٥–٢٢ ألف جنيه',
  '10k–14k EGP': '١٠–١٤ ألف جنيه',
  'Search': 'بحث',
  'People': 'الأشخاص',
  'Apply Now': 'قدّم الآن',
  'Apply Filters': 'تطبيق التصفية',
  'Filters': 'تصفية',
  'Reset': 'إعادة ضبط',
  'See all': 'عرض الكل',
  'Apply for this job?': 'هل تريد التقديم لهذه الوظيفة؟',
  'You are about to apply for': 'أنت على وشك التقديم على',
  'Job saved successfully': 'تم حفظ الوظيفة بنجاح',
  'Job removed from saved jobs': 'تمت إزالة الوظيفة من المحفوظات',
  'Messages only': 'الرسائل فقط',
  'Dark mode': 'الوضع الداكن',
  'English': 'الإنجليزية',
  'العربية': 'العربية',
  'Small': 'صغير',
  'Medium': 'متوسط',
  'Large': 'كبير',
  'OK': 'حسنًا',
  'Delete account': 'حذف الحساب',
  'Language': 'اللغة',
  'Font size': 'حجم الخط',
  'Privacy': 'الخصوصية',
  'Support': 'الدعم',
  'Account': 'الحساب',
  'Preferences': 'التفضيلات',
  'About Workfolio': 'عن ووركفوليو',
  'Help center': 'مركز المساعدة',
  'Send feedback': 'إرسال ملاحظات',
  'Log out': 'تسجيل الخروج',
  'Log out?': 'تسجيل الخروج؟',
  'Are you sure you want to log out of Workfolio?':
      'هل أنت متأكد أنك تريد تسجيل الخروج من ووركفوليو؟',
  'Remember me': 'تذكرني',
  'Forgot password?': 'هل نسيت كلمة المرور؟',
  'or continue with': 'أو تابع باستخدام',
  'Password': 'كلمة المرور',
  'Email': 'البريد الإلكتروني',
  'Sign in': 'تسجيل الدخول',
  'Sign up': 'إنشاء حساب',
  'Log in': 'تسجيل الدخول',
  'Everyone starts somewhere': 'كل شخص يبدأ من مكان ما',
  'A better place to build your next chapter.':
      'المكان الأفضل لبناء خطوتك القادمة.',
  'A community for creative work': 'مجتمع للعمل الإبداعي',
  'Google': 'جوجل',
  'Your next big thing\nstarts here.': 'خطوتك الكبيرة القادمة\nتبدأ من هنا.',
  'Meet your community. Find your next opportunity.':
      'تعرّف على مجتمعك. واكتشف فرصتك القادمة.',
  'This skill is part of': 'هذه المهارة جزء من الملف الشخصي لـ',
  'Profile updated successfully.': 'تم تحديث الملف الشخصي بنجاح.',
  'Profile details copied to the clipboard.': 'تم نسخ تفاصيل الملف الشخصي.',
  'Close': 'إغلاق',
  'Save changes': 'حفظ التغييرات',
  'Tell us about yourself': 'اكتب نبذة عن نفسك',
  'Personal information': 'المعلومات الشخصية',
  'Your Workfolio account details': 'تفاصيل حسابك في ووركفوليو',
  'Edit your profile details': 'عدّل تفاصيل ملفك الشخصي',
  'Password and security': 'كلمة المرور والأمان',
  'Manage your password and sign-in options':
      'إدارة كلمة المرور وخيارات تسجيل الدخول',
  'Choose what you hear about': 'اختر الإشعارات التي تصلك',
  'Push notifications': 'إشعارات فورية',
  'Updates about messages, jobs, and activity':
      'تحديثات الرسائل والوظائف والنشاط',
  'Email updates': 'تحديثات البريد الإلكتروني',
  'Recommendations and product news': 'التوصيات وأخبار المنتج',
  'Limit push alerts to direct messages':
      'اقتصار التنبيهات الفورية على الرسائل المباشرة',
  'Control what other people can see': 'تحكم فيما يمكن للآخرين رؤيته',
  'Available for work': 'متاح للعمل',
  'Show availability': 'إظهار حالة التوفر',
  'Let clients know you are open to opportunities':
      'أخبر العملاء أنك منفتح على الفرص',
  'Customize your Workfolio experience': 'خصص تجربتك في ووركفوليو',
  'Adjust text size across the app': 'غيّر حجم النص في التطبيق',
  'We are here if you need a hand': 'نحن هنا لمساعدتك',
  'Find answers to common questions': 'اعثر على إجابات للأسئلة الشائعة',
  'Tell us what we can improve': 'أخبرنا كيف يمكننا التحسين',
  'Manage your account, preferences, and privacy.':
      'أدر حسابك وتفضيلاتك وخصوصيتك.',
  'Your profile': 'ملفك الشخصي',
  'Submitted': 'تم الإرسال',
  'No messages found': 'لم يتم العثور على رسائل',
  'Post copied': 'تم نسخ المنشور',
  'Post saved': 'تم حفظ المنشور',
  'Post removed from saved': 'تمت إزالة المنشور من المحفوظات',
  'Post link copied': 'تم نسخ رابط المنشور',
  'Report submitted for review': 'تم إرسال البلاغ للمراجعة',
  'Your post was published!': 'تم نشر منشورك!',
  'Image upload is not connected yet.': 'رفع الصور غير متاح حاليًا.',
  'You expressed interest in this project': 'أبديت اهتمامك بهذا المشروع',
  'Interest removed': 'تم إلغاء الاهتمام',
  'This sounds like a fun project!': 'يبدو هذا مشروعًا ممتعًا!',
  'Thanks for sharing the brief.': 'شكرًا لمشاركة تفاصيل المشروع.',
  'That sounds right up my alley ✨ Want to send over a little more detail?':
      'هذا يناسبني تمامًا ✨ هل يمكنك إرسال مزيد من التفاصيل؟',
  'That sounds like a fun project!': 'يبدو هذا مشروعًا ممتعًا!',
  'Cairo, Egypt': 'القاهرة، مصر',
  'Alexandria, Egypt': 'الإسكندرية، مصر',
  'The team has not answered yet.': 'لم يرد الفريق بعد.',
  'The Workfolio team has replied.': 'رد فريق ووركفوليو.',
  'Something went wrong. Please try again.':
      'حدث خطأ. يُرجى المحاولة مرة أخرى.',
  'Filter Jobs': 'تصفية الوظائف',
  'Work Mode': 'نظام العمل',
  'Job Information': 'معلومات الوظيفة',
  'About this opportunity': 'عن هذه الفرصة',
  'Explore this opportunity and find out if it matches your goals.':
      'استكشف هذه الفرصة واكتشف مدى توافقها مع أهدافك.',
  'Application flow is not connected yet.':
      'التقديم على الوظائف غير متاح حاليًا.',
  'No jobs found': 'لم يتم العثور على وظائف',
  'Try changing your search or filters.': 'جرّب تغيير البحث أو عوامل التصفية.',
  'Find your next opportunity': 'اعثر على فرصتك القادمة',
  'Curated roles where your ideas can make a difference.':
      'فرص منتقاة يمكنك من خلالها إحداث فرق بأفكارك.',
  'Recently added': 'أضيفت حديثًا',
  'Title, skill, or company': 'المسمى الوظيفي أو المهارة أو الشركة',
  'Post a project': 'انشر مشروعًا',
  'Tell freelancers what you need and find the right person for your project.':
      'اشرح للمستقلين ما تحتاج إليه واعثر على الشخص المناسب لمشروعك.',
  'Submit project': 'إرسال المشروع',
  'Project details submitted! Backend publishing is not connected yet.':
      'تم إرسال تفاصيل المشروع! النشر عبر الخادم غير متاح حاليًا.',
  'Find the right creative': 'اعثر على المبدع المناسب',
  'Bring your ideas to life with talented people ready to make them happen.':
      'حوّل أفكارك إلى واقع مع مبدعين موهوبين مستعدين لتنفيذها.',
  'Make your next idea real.': 'حوّل فكرتك القادمة إلى واقع.',
  'Post your project, explore creative specialists and find the perfect match.':
      'انشر مشروعك، واستكشف المبدعين، واعثر على الشخص الأنسب.',
  'Recommended freelancers': 'مستقلون مقترحون',
  'Top rated': 'الأعلى تقييمًا',
  'No freelancers found yet': 'لم يتم العثور على مستقلين بعد',
  'Show all freelancers': 'عرض جميع المستقلين',
  'People to know': 'تعرّف على هؤلاء المبدعين',
  'Trending skills': 'المهارات الرائجة',
  'Create account': 'إنشاء حساب',
  'Create your account': 'أنشئ حسابك',
  'Welcome back': 'مرحبًا بعودتك',
  'Already have an account? ': 'لديك حساب بالفعل؟ ',
  'New to Workfolio? ': 'جديد في ووركفوليو؟ ',
  'Create an account': 'إنشاء حساب',
  'By continuing, you agree to our Terms and Privacy Policy.':
      'بالمتابعة، فإنك توافق على الشروط وسياسة الخصوصية.',
  'Meet talented people, find meaningful opportunities, and show the world what you do best.':
      'تعرّف على أشخاص موهوبين، واكتشف فرصًا مميزة، وشارك أفضل أعمالك.',
  'Feedback type': 'نوع الملاحظة',
  'Your feedback': 'ملاحظاتك',
  'Full name': 'الاسم الكامل',
  'Job title': 'المسمى الوظيفي',
  'Location': 'الموقع',
  'About you': 'نبذة عنك',
  'Type your response...': 'اكتب ردك...',
  'Your question': 'سؤالك',
  'Add attachment': 'إضافة مرفق',
  'Just now': 'الآن',
  'Published': 'تم النشر',
  'Brand designer · 2h ago': 'مصمم هوية تجارية · منذ ساعتين',
  'Your next big thing\\nstarts here.': 'خطوتك الكبيرة القادمة\\nتبدأ من هنا.',
  'Discover people, opportunities, and ideas.':
      'اكتشف أشخاصًا وفرصًا وأفكارًا.',
  'Explore Workfolio': 'استكشف ووركفوليو',
  'Figma': 'فيجما',
  'Prototyping': 'النماذج الأولية',
  'Brand systems': 'أنظمة الهوية التجارية',
  'Art direction': 'الإخراج الفني',
  'Finance app': 'تطبيق مالي',
  'Community platform': 'منصة مجتمعية',
  'Healthcare app': 'تطبيق للرعاية الصحية',
  'Tools: ': 'الأدوات: ',
  'Such a beautiful direction.': 'اتجاه تصميمي جميل جدًا.',
  'Love the warm color palette!': 'أحب لوحة الألوان الدافئة!',
  'Could not load profile. Please try again.':
      'تعذر تحميل الملف الشخصي. حاول مرة أخرى.',
  'Search title, skill, or company': 'ابحث حسب المسمى أو المهارة أو الشركة',
  'Name': 'الاسم',
  'Professional title': 'المسمى الوظيفي',
  'Version': 'الإصدار',
  'Platform': 'المنصة',
  'Send': 'إرسال',
  'Frequently asked questions': 'الأسئلة الشائعة',
  'Password must be at least 8 characters':
      'يجب أن تتكون كلمة المرور من ٨ أحرف على الأقل',
  'Passwords do not match': 'كلمتا المرور غير متطابقتين',
  'Account security status': 'حالة أمان الحساب',
  'Share an update or a project...': 'شارك تحديثًا أو مشروعًا...',
  'Career guidance': 'الإرشاد المهني',
  'Contracts & payments': 'العقود والمدفوعات',
  'Profile details saved on this device':
      'تم حفظ بيانات الملف الشخصي على هذا الجهاز',
  'There are no recommended freelancers right now.':
      'لا يوجد مستقلون مقترحون حاليًا.',
  'Everyone starts\\nsomewhere.': 'كل شخص يبدأ\\nمن مكان ما.',
  'First name': 'الاسم الأول',
  'Email address': 'البريد الإلكتروني',
  'Confirm password': 'تأكيد كلمة المرور',
  'Terms': 'الشروط',
  'Privacy Policy': 'سياسة الخصوصية',
  'Workfolio': 'ووركفوليو',
  'The form is validated, but changing the real password requires an authentication backend':
      'تم التحقق من النموذج، لكن تغيير كلمة المرور يحتاج إلى ربط خدمة المصادقة',
  'Responded': 'تم الرد',
  'Read more': 'اقرأ المزيد',
  'All caught up': 'لا توجد إشعارات جديدة.',
  'Select a category': 'اختر فئة',
  'Filter by category': 'تصفية حسب الفئة',
  'Select work mode': 'اختر نظام العمل',
  'Comment': 'تعليق',
  'Repost': 'إعادة نشر',
  'Send message': 'إرسال رسالة',
  'Attachments': 'المرفقات',
  'Next': 'التالي',
  'Back': 'رجوع',
  'Contact us': 'تواصل معنا',
  'Report': 'إبلاغ',
  'Delete': 'حذف',
  'Edit': 'تعديل',
  'Apply': 'تقديم',
  'Please try again.': 'يُرجى المحاولة مرة أخرى.',
  'Explore this opportunity and discover how it can help you grow.':
      'استكشف هذه الفرصة واكتشف كيف يمكن أن تساعدك على التطور.',
  'At least 8 characters': '٨ أحرف على الأقل',
  'Your name': 'اسمك',
  'you@example.com': 'you@example.com',
  'Suggestion': 'اقتراح',
  'Bug report': 'الإبلاغ عن مشكلة',
  'Other': 'أخرى',
  'Department': 'القسم',
  'Phone number': 'رقم الهاتف',
  'Remote · MENA': 'عن بُعد · الشرق الأوسط وشمال أفريقيا',
  'The profile is not available.': 'الملف الشخصي غير متاح.',
  'A simple banking experience designed to make everyday money management easier.':
      'تجربة مصرفية بسيطة لتسهيل إدارة الأموال يوميًا.',
  'A concept that helps people discover local places, shops, and experiences.':
      'فكرة تساعد الأشخاص على اكتشاف الأماكن والمتاجر والتجارب المحلية.',
  'A calm and accessible health experience focused on daily wellbeing.':
      'تجربة صحية هادئة وسهلة الاستخدام تركز على العافية اليومية.',
  'I create clear, human-centered digital experiences. Currently exploring product design, visual storytelling, and the little details that make a product feel right.':
      'أصمم تجارب رقمية واضحة تتمحور حول الإنسان. أستكشف حاليًا تصميم المنتجات والسرد البصري والتفاصيل الصغيرة التي تمنح المنتج إحساسه المناسب.',
  'Start a conversation': 'ابدأ محادثة',
  'Explore this opportunity and find out if it matches your skills and career goals.':
      'استكشف هذه الفرصة واكتشف مدى توافقها مع مهاراتك وأهدافك المهنية.',
  'Explore this opportunity and discover how it matches your skills and career goals.':
      'استكشف هذه الفرصة واكتشف مدى توافقها مع مهاراتك وأهدافك المهنية.',
  'Start building your Workfolio profile.':
      'ابدأ في إنشاء ملفك الشخصي على ووركفوليو.',
  'Sign in to continue to your Workfolio.':
      'سجّل الدخول لمتابعة استخدام ووركفوليو.',
  'Enter your name': 'أدخل اسمك',
  'Enter a valid email address': 'أدخل بريدًا إلكترونيًا صالحًا',
  'Use at least 8 characters': 'استخدم ٨ أحرف على الأقل',
  'Project title': 'عنوان المشروع',
  'Specialty': 'التخصص',
  'Project description': 'وصف المشروع',
  'Budget (optional)': 'الميزانية (اختياري)',
  'e.g. Brand identity for a new business': 'مثال: هوية تجارية لمشروع جديد',
  'Select specialty': 'اختر التخصص',
  'Describe your project, requirements and expectations...':
      'اكتب وصف المشروع ومتطلباته وتوقعاتك...',
  'e.g. 5000 EGP': 'مثال: ٥٠٠٠ جنيه',
  'Please enter a project title': 'يرجى إدخال عنوان المشروع',
  'Please describe your project': 'يرجى وصف المشروع',
  'Add a little more detail': 'أضف مزيدًا من التفاصيل',
  'Please enter a subject and message': 'يرجى إدخال الموضوع والرسالة',
  'Help us improve Workfolio': 'ساعدنا على تحسين ووركفوليو',
  'Please enter a subject': 'يرجى إدخال الموضوع',
  'Project details submitted!': 'تم إرسال تفاصيل المشروع!',
  'Your next big thing starts here.': 'خطوتك الكبيرة القادمة تبدأ من هنا.',
  'Everyone starts somewhere.': 'كل شخص يبدأ من مكان ما.',
  'No recommended jobs found': 'لم يتم العثور على وظائف مقترحة',
  'Enter a subject': 'أدخل الموضوع',
  'Enter a message': 'أدخل الرسالة',
  'Attached document': 'مستند مرفق',
  'No notifications yet': 'لا توجد إشعارات بعد',
  'Portfolio:': 'معرض الأعمال:',
  'Workfolio account details': 'تفاصيل حساب ووركفوليو',
  'Authentication is not connected yet.': 'لم يتم ربط المصادقة بعد.',
  'Authentication is not connected yet. Connect the logout action to your backend to end the real session.':
      'لم يتم ربط المصادقة بعد. اربط تسجيل الخروج بالخادم لإنهاء الجلسة الفعلية.',
  'Post project': 'انشر مشروعًا',
  'Permanent account deletion': 'حذف الحساب نهائيًا',
  'Upload image': 'رفع صورة',
  'Show translation': 'عرض الترجمة',
  'Hide translation': 'إخفاء الترجمة',
  'Translation is unavailable for this post.':
      'الترجمة غير متاحة لهذا المنشور.',
  'Admin Consultation Dashboard': 'لوحة إدارة الاستشارات',
  'Consultation status': 'حالة الاستشارة',
  'Freelance contract question': 'سؤال عن عقد العمل الحر',
  'Get guidance from the Workfolio team.':
      'احصل على إرشادات من فريق ووركفوليو.',
  'Pending response': 'بانتظار الرد',
  'Platform support': 'دعم المنصة',
  'Profile & portfolio': 'الملف الشخصي ومعرض الأعمال',
  'Read the question and submit a response below.':
      'اقرأ السؤال وأرسل ردك أدناه.',
  'Review questions and send a response.': 'راجع الأسئلة وأرسل ردًا.',
  'Team dashboard': 'لوحة الفريق',
  'What details should I confirm before starting a freelance project?':
      'ما التفاصيل التي ينبغي تأكيدها قبل بدء مشروع عمل حر؟',
  'What should I prioritize when refreshing my design portfolio?':
      'ما الأولويات عند تحديث معرض أعمالي في التصميم؟',
  'No matching jobs found': 'لم يتم العثور على وظائف مطابقة',
  'No matching people found': 'لم يتم العثور على أشخاص مطابقين',
  'People you might like': 'أشخاص قد يعجبونك',
  'Recommended jobs': 'وظائف مقترحة',
  'Job added to saved jobs': 'تمت إضافة الوظيفة إلى المحفوظات',
  'Remove from saved': 'إزالة من المحفوظات',
  'Save job': 'حفظ الوظيفة',
  'Know someone great?': 'هل تعرف شخصًا مميزًا؟',
  'Liked': 'أعجبك',
  'Post deleted': 'تم حذف المنشور',
  'Reposted': 'أُعيد نشره',
  'UI design': 'تصميم واجهات المستخدم',
  'Add image': 'إضافة صورة',
  'Unsave post': 'إزالة المنشور من المحفوظات',
  'Save post': 'حفظ المنشور',
  'Discover creatives you might want to work with.':
      'اكتشف مبدعين قد ترغب في العمل معهم.',
  'Can I delete my account?': 'هل يمكنني حذف حسابي؟',
  'Can I turn off notifications?': 'هل يمكنني إيقاف الإشعارات؟',
  'Change password': 'تغيير كلمة المرور',
  'Confirm deletion request': 'تأكيد طلب الحذف',
  'Confirm new password': 'تأكيد كلمة المرور الجديدة',
  'Current password': 'كلمة المرور الحالية',
  'How do I change font size?': 'كيف أغيّر حجم الخط؟',
  'How do I edit my profile?': 'كيف أعدّل ملفي الشخصي؟',
  'Feedback saved on this device. Sending it to the team requires a backend connection.':
      'تم حفظ ملاحظاتك على هذا الجهاز. يتطلب إرسالها إلى الفريق الاتصال بالخادم.',
  'Google sign in is not connected yet.':
      'تسجيل الدخول عبر جوجل غير متاح حاليًا.',
  'Local security settings are available on this device.':
      'إعدادات الأمان المحلية متاحة على هذا الجهاز.',
  'New password': 'كلمة المرور الجديدة',
  'The account will not be deleted now.': 'لن يتم حذف الحساب الآن.',
  'This action cannot be undone.': 'لا يمكن التراجع عن هذا الإجراء.',
  'Use the switches in Notifications to choose what you receive.':
      'استخدم مفاتيح الإشعارات لاختيار ما ترغب في استلامه.',
  'Account type': 'نوع الحساب',
  'Choose account type': 'اختر نوع الحساب',
  'Hirer': 'باحث عن مستقلين',
  'Freelancer': 'مستقل',
  'Company': 'شركة',
  'Freelance categories · choose up to 6':
      'مجالات العمل الحر · اختر حتى ٦ مجالات',
  'Designer': 'مصمم',
  'Marketer': 'مسوّق',
  'Developer': 'مطور',
  'Writer': 'كاتب',
  'Photographer': 'مصور',
  'Video editor': 'محرر فيديو',
  'Animator': 'مصمم رسوم متحركة',
  'Product manager': 'مدير منتجات',
  'UX researcher': 'باحث تجربة المستخدم',
  'What are you hiring for?': 'ما نوع التوظيف الذي تبحث عنه؟',
  'Freelance projects': 'مشاريع عمل حر',
  'Full-time roles': 'وظائف بدوام كامل',
  'Both': 'كلاهما',
  'Select hiring need': 'اختر احتياج التوظيف',
  'Legal company name': 'الاسم القانوني للشركة',
  'Registered company name': 'اسم الشركة المسجل',
  'Company registration number': 'رقم تسجيل الشركة',
  'Registration number': 'رقم التسجيل',
  'Upload legal documents': 'رفع المستندات القانونية',
  'Scan with camera': 'مسح بالكاميرا',
  'Create post': 'إنشاء منشور',
  'Upload portfolio': 'رفع عمل إلى معرض الأعمال',
  'Upload portfolio work': 'رفع عمل إلى معرض الأعمال',
  'Description': 'الوصف',
  'Add project image': 'إضافة صورة للمشروع',
  'Change image': 'تغيير الصورة',
  'Add to portfolio': 'إضافة إلى معرض الأعمال',
  'Pinned': 'مثبّت',
  'Posts and reposts': 'المنشورات وإعادات النشر',
  'Pin to profile': 'تثبيت في الملف الشخصي',
  'Unpin': 'إلغاء التثبيت',
  'Your post': 'منشورك',
  'Add legal and verification documents':
      'أضف المستندات القانونية ومستندات التحقق',
  'Add identity verification documents': 'أضف مستندات التحقق من الهوية',
  'Add identity document': 'أضف مستند إثبات الهوية',
  'Choose at least one freelance category.':
      'اختر مجالًا واحدًا على الأقل للعمل الحر.',
  'You can choose up to 6 categories.': 'يمكنك اختيار حتى ٦ مجالات.',
  'Add company legal documents to continue.':
      'أضف مستندات الشركة القانونية للمتابعة.',
  'Enter your company name': 'أدخل اسم الشركة',
  'Enter company registration number': 'أدخل رقم تسجيل الشركة',
  'Verification pending': 'التحقق قيد المراجعة',
  'Identity verification': 'التحقق من الهوية',
  'Take a photo of your ID and a selfie. You can skip this for now; your profile will stay Pending and posting remains locked until approval.':
      'التقط صورة لهويتك وصورة شخصية. يمكنك تخطي ذلك الآن؛ سيظل ملفك قيد المراجعة والنشر مقفلًا حتى الاعتماد.',
  'Your legal company documents are submitted for review. Your account will stay Pending until the company is approved.':
      'تم إرسال مستندات الشركة القانونية للمراجعة. سيظل الحساب قيد الانتظار حتى اعتماد الشركة.',
  'Take ID photo': 'التقط صورة الهوية',
  'ID photo captured · retake': 'تم تصوير الهوية · أعد التصوير',
  'Take selfie': 'التقط صورة شخصية',
  'Selfie captured · retake': 'تم التقاط الصورة الشخصية · أعد التصوير',
  'Photos are saved on this device in this demo; secure upload and review are not connected.':
      'تُحفظ الصور على هذا الجهاز في النسخة التجريبية؛ الرفع الآمن والمراجعة غير متصلين.',
  'Photos are saved locally in this demo; secure upload and admin review are not connected.':
      'تُحفظ الصور محليًا في النسخة التجريبية؛ الرفع الآمن ومراجعة الإدارة غير متصلين.',
  'Allow camera access to take the verification photo.':
      'اسمح بالوصول إلى الكاميرا لالتقاط صورة التحقق.',
  'Skip for now': 'تخطي الآن',
  'Submit for review': 'إرسال للمراجعة',
  'Continue later': 'المتابعة لاحقًا',
  'View profile': 'عرض الملف الشخصي',
  'Retake ID photo': 'أعد تصوير الهوية',
  'Retake selfie': 'أعد التقاط الصورة الشخصية',
  'Submitted for review · Pending': 'تم الإرسال للمراجعة · قيد الانتظار',
  'Verification submitted. Your status is Pending.':
      'تم إرسال التحقق. حالتك قيد الانتظار.',
  'Photo saved. Verification remains pending.':
      'تم حفظ الصورة. وما زال التحقق قيد المراجعة.',
  'Identity verified': 'تم التحقق من الهوية',
  'Verified': 'تم التحقق',
  'Pending': 'قيد الانتظار',
  'Your profile is waiting for identity review. You can use Workfolio, but posting stays locked until verification is approved.':
      'ملفك بانتظار مراجعة الهوية. يمكنك استخدام ووركفوليو، لكن النشر سيظل مقفلًا حتى اعتماد التحقق.',
  'Upload verification documents': 'رفع مستندات التحقق',
  'Continue': 'متابعة',
  'Account type: Freelancer': 'نوع الحساب: مستقل',
  'Account type: Hirer': 'نوع الحساب: باحث عن مستقلين',
  'Account type: Company': 'نوع الحساب: شركة',
  'Add identity documents for review.': 'أضف مستندات الهوية للمراجعة.',
  'Document names added. Verification remains pending.':
      'تمت إضافة أسماء المستندات. وما زال التحقق قيد المراجعة.',
  'This demo records file names and photos locally; secure upload and admin review are not connected yet.':
      'تُسجل أسماء الملفات والصور محليًا في هذه النسخة التجريبية؛ الرفع الآمن ومراجعة الإدارة غير متصلين بعد.',
  'verification files selected.': 'مستندات تحقق محددة.',
  'Hiring for: Freelance projects': 'التوظيف من أجل: مشاريع عمل حر',
  'Hiring for: Full-time roles': 'التوظيف من أجل: وظائف بدوام كامل',
  'Hiring for: Both': 'التوظيف من أجل: كليهما',
  'Upload profile photo': 'رفع صورة الملف الشخصي',
  'Verification is pending. Posting unlocks after approval.':
      'التحقق قيد المراجعة. سيتاح النشر بعد الاعتماد.',
};

class AppText extends StatelessWidget {
  const AppText(
    this.data, {
    super.key,
    this.style,
    this.strutStyle,
    this.textAlign,
    this.textDirection,
    this.locale,
    this.softWrap,
    this.overflow,
    this.textScaler,
    this.maxLines,
    this.semanticsLabel,
    this.textWidthBasis,
    this.textHeightBehavior,
    this.selectionColor,
  });

  final String data;
  final TextStyle? style;
  final StrutStyle? strutStyle;
  final TextAlign? textAlign;
  final TextDirection? textDirection;
  final Locale? locale;
  final bool? softWrap;
  final TextOverflow? overflow;
  final TextScaler? textScaler;
  final int? maxLines;
  final String? semanticsLabel;
  final TextWidthBasis? textWidthBasis;
  final TextHeightBehavior? textHeightBehavior;
  final Color? selectionColor;

  @override
  Widget build(BuildContext context) => Text(
    appString(context, data),
    style: style,
    strutStyle: strutStyle,
    textAlign: textAlign,
    textDirection: textDirection,
    locale: locale,
    softWrap: softWrap,
    overflow: overflow,
    textScaler: textScaler,
    maxLines: maxLines,
    semanticsLabel: semanticsLabel,
    textWidthBasis: textWidthBasis,
    textHeightBehavior: textHeightBehavior,
    selectionColor: selectionColor,
  );
}
