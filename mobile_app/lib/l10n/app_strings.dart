class AppStrings {
  static String appTitle(String lang) =>
      lang == 'sd' ? 'خبرون' : 'خبریں';

  static String tabFeed(String lang) =>
      lang == 'sd' ? 'تازيون خبرون' : 'تازہ خبریں';

  static String tabBookmarks(String lang) =>
      lang == 'sd' ? 'محفوظ ٿيل' : 'محفوظ شدہ';

  static String tabAbout(String lang) =>
      lang == 'sd' ? 'بابت' : 'ہمارے بارے میں';

  static String offlineBanner(String lang) => lang == 'sd'
      ? 'آف لائن موڊ: محفوظ ڪيل خبرون ڏيکاريون پيون وڃن.'
      : 'آف لائن موڈ: محفوظ شدہ خبریں دکھائی جا رہی ہیں۔';

  static String emptyFeed(String lang) => lang == 'sd'
      ? 'ڪا به خبر موجود ناهي.'
      : 'کوئی خبر موجود نہیں ہے۔';

  static String emptyBookmarks(String lang) => lang == 'sd'
      ? 'اڃا تائين ڪا به خبر محفوظ نه ڪئي وئي آهي.'
      : 'ابھی تک کوئی خبر محفوظ نہیں کی گئی۔';

  static String openOriginal(String lang) => lang == 'sd'
      ? 'اصل خبر کوليو'
      : 'اصل خبر کھولیں';

  static String fontSizeLabel(String lang) =>
      lang == 'sd' ? 'اکرن جي سائيز' : 'فونٹ سائز';

  static String sizeSmall(String lang) => lang == 'sd' ? 'ننڍو' : 'چھوٹا';
  static String sizeMedium(String lang) => lang == 'sd' ? 'وچولو' : 'درمیانہ';
  static String sizeLarge(String lang) => lang == 'sd' ? 'وڏو' : 'بڑا';

  static String editorialPolicyTitle(String lang) => lang == 'sd'
      ? 'ادارتي پاليسي'
      : 'ادارتی پالیسی';

  static String editorialPolicyBody(String lang) => lang == 'sd'
      ? 'هي ايپ اخبارن جي پي ڊي ايف مان AI جي مدد سان تيار ڪيل مختصر اردو ۽ سنڌي خلاصا پيش ڪري ٿي. ڪنهن به غلطي جي صورت ۾ هيٺ ڏنل اي ميل تي رابطو ڪريو.'
      : 'یہ ایپ اخبارات کی پی ڈی ایف سے AI کی مدد سے تیار کردہ مختصر اردو اور سندھی خلاصے پیش کرتی ہے۔ کسی بھی غلطی کی صورت میں نیچے دیے گئے ای میل پر رابطہ کریں۔';

  static String sourcesTitle(String lang) =>
      lang == 'sd' ? 'ذريعا' : 'ذرائع';

  static String privacyPolicy(String lang) => lang == 'sd'
      ? 'پرائيويسي پاليسي (ذاتي ڊيٽا گڏ ناهي ڪئي ويندي)'
      : 'پرائیویسی پالیسی (کوئی ذاتی ڈیٹا جمع نہیں کیا جاتا)';

  static String fontFamilyFor(String lang) =>
      lang == 'sd' ? 'MBBhittai' : 'JameelNoori';

  static double lineHeightFor(String lang) => lang == 'sd' ? 1.8 : 2.2;
}
