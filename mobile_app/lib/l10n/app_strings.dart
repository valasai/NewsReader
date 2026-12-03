class AppStrings {
  static String appTitle(String lang) {
    if (lang == 'sd') return 'خبرون';
    if (lang == 'en') return 'News Digest';
    return 'خبریں';
  }

  static String chooseLanguage(String lang) {
    if (lang == 'sd') return 'ٻولي چونڊيو';
    if (lang == 'en') return 'Choose Reading Language';
    return 'زبان منتخب کریں';
  }

  static String tabFeed(String lang) {
    if (lang == 'sd') return 'تازيون خبرون';
    if (lang == 'en') return 'Headlines';
    return 'تازہ خبریں';
  }

  static String tabBookmarks(String lang) {
    if (lang == 'sd') return 'محفوظ ٿيل';
    if (lang == 'en') return 'Bookmarks';
    return 'محفوظ شدہ';
  }

  static String tabAbout(String lang) {
    if (lang == 'sd') return 'بابت';
    if (lang == 'en') return 'About';
    return 'ہمارے بارے میں';
  }

  static String offlineBanner(String lang) {
    if (lang == 'sd') return 'آف لائن موڊ: محفوظ ڪيل خبرون ڏيکاريون پيون وڃن.';
    if (lang == 'en') return 'Offline mode: showing cached articles.';
    return 'آف لائن موڈ: محفوظ شدہ خبریں دکھائی جا رہی ہیں۔';
  }

  static String emptyFeed(String lang) {
    if (lang == 'sd') return 'ڪا به خبر موجود ناهي.';
    if (lang == 'en') return 'No articles available.';
    return 'کوئی خبر موجود نہیں ہے۔';
  }

  static String emptyBookmarks(String lang) {
    if (lang == 'sd') return 'اڃا تائين ڪا به خبر محفوظ نه ڪئي وئي آهي.';
    if (lang == 'en') return 'No bookmarked articles yet.';
    return 'ابھی تک کوئی خبر محفوظ نہیں کی گئی۔';
  }

  static String openOriginal(String lang) {
    if (lang == 'sd') return 'اصل خبر کوليو';
    if (lang == 'en') return 'Open Original';
    return 'اصل خبر کھولیں';
  }

  static String fontSizeLabel(String lang) {
    if (lang == 'sd') return 'اکرن جي سائيز';
    if (lang == 'en') return 'Font Size';
    return 'فونٹ سائز';
  }

  static String sizeSmall(String lang) {
    if (lang == 'sd') return 'ننڍو';
    if (lang == 'en') return 'Small';
    return 'چھوٹا';
  }

  static String sizeMedium(String lang) {
    if (lang == 'sd') return 'وچولو';
    if (lang == 'en') return 'Medium';
    return 'درمیانہ';
  }

  static String sizeLarge(String lang) {
    if (lang == 'sd') return 'وڏو';
    if (lang == 'en') return 'Large';
    return 'بڑا';
  }

  static String editorialPolicyTitle(String lang) {
    if (lang == 'sd') return 'ادارتي پاليسي';
    if (lang == 'en') return 'Editorial Policy';
    return 'ادارتی پالیسی';
  }

  static String editorialPolicyBody(String lang) {
    if (lang == 'sd') {
      return 'هي ايپ اخبارن جي پي ڊي ايف مان AI جي مدد سان تيار ڪيل اردو، سنڌي ۽ انگريزي خلاصا پيش ڪري ٿي. ڪنهن به غلطي جي صورت ۾ هيٺ ڏنل اي ميل تي رابطو ڪريو.';
    }
    if (lang == 'en') {
      return 'This app presents AI-assisted news digests in Urdu, Sindhi, and English from newspaper PDFs. For corrections, contact the email below.';
    }
    return 'یہ ایپ اخبارات کی پی ڈی ایف سے AI کی مدد سے تیار کردہ اردو، سندھی اور انگریزی خلاصے پیش کرتی ہے۔ کسی بھی غلطی کی صورت میں نیچے دیے گئے ای میل پر رابطہ کریں۔';
  }

  static String sourcesTitle(String lang) {
    if (lang == 'sd') return 'ذريعا';
    if (lang == 'en') return 'Sources';
    return 'ذرائع';
  }

  static String privacyPolicy(String lang) {
    if (lang == 'sd') return 'پرائيويسي پاليسي (ذاتي ڊيٽا گڏ ناهي ڪئي ويندي)';
    if (lang == 'en') return 'Privacy Policy (no personal data collected)';
    return 'پرائیویسی پالیسی (کوئی ذاتی ڈیٹا جمع نہیں کیا جاتا)';
  }

  static String? fontFamilyFor(String lang) {
    if (lang == 'sd') return 'MBBhittai';
    if (lang == 'en') return null;
    return 'JameelNoori';
  }

  static double lineHeightFor(String lang) {
    if (lang == 'sd') return 1.8;
    if (lang == 'en') return 1.5;
    return 2.2;
  }

  static bool isRtl(String lang) => lang != 'en';
}
