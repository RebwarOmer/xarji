/**
 * XARJI | خەرجی - Multilingual & Interactive Controller
 */

const translations = {
  ckb: {
    subtitle: "سیستەمی ژیرانەی بەڕێوەبردنی خەرجی و دارایی",
    description: "خەرجییەکانت، داهاتت و قەرزەکانت بە ئاسانی و بە بەرزترین ئاستی ئاسایش تۆمار بکە. بەبێ پێویستی بە ئینتەرنێت!",
    download_android: "دابەزاندن بۆ ئەندرۆید (APK)",
    android_subtext: "وەشانی APK • ڕاستەوخۆ",
    ios_button: "بۆ ئایفۆن (iOS)",
    ios_subtext: "App Store",
    ios_badge: "بەم زووانە",
    spec_offline: "١٠٠٪ ئۆفلاین",
    spec_secure: "پارێزراو بە شوفرە",
    f1_title: "١٠٠٪ ئۆفلاین و تایبەت",
    f1_desc: "هەموو زانیارییەکانت تەنها لەسەر مۆبایلەکەت دەمێننەوە بە بەکارهێنانی بنکەی زانیاری SQLite.",
    f2_title: "پاراستنی داهات بە شوفرە",
    f2_desc: "قوفڵکردنی شاشەی داهات بە كۆدی نهێنی بۆ پاراستنی نهێنییە داراییەکانت.",
    f3_title: "پشتگیری فرە-دراو",
    f3_desc: "بەڕێوەبردنی ئاسانی ژمێرکاری بە دیناری عێراقی (IQD)، دۆلار (USD) و یۆرۆ (EUR).",
    f4_title: "تۆماری قەرز و قیست",
    f4_desc: "بەدواداچوونی ورد بۆ قەرزەکانت و دانەوەیان بە شێوازێکی رێکخراو.",
    widget_income: "داهات",
    widget_expense: "خەرجی",
    widget_offline: "داتای ئۆفلاین",
    widget_protected: "١٠٠٪ پارێزراو",
    footer_text: "© ٢٠٢٦ Xarji | خەرجی. هەموو مافەکانی پارێزراوە."
  },

  en: {
    subtitle: "Smart Personal Expense & Budget Tracker",
    description: "Track your daily expenses, manage income, and organize debts effortlessly with complete privacy. 100% offline app!",
    download_android: "Download for Android (APK)",
    android_subtext: "APK Version • Direct Download",
    ios_button: "iPhone (iOS)",
    ios_subtext: "App Store",
    ios_badge: "Coming Soon",
    spec_offline: "100% Offline",
    spec_secure: "PIN Protected",
    f1_title: "100% Offline & Private",
    f1_desc: "All your data stays securely on your device using local SQLite database.",
    f2_title: "Passcode Protected Income",
    f2_desc: "Lock sensitive income screens behind a secure PIN code for complete privacy.",
    f3_title: "Multi-Currency Support",
    f3_desc: "Seamlessly manage transactions in Iraqi Dinar (IQD), US Dollar (USD), and Euro (EUR).",
    f4_title: "Debt & Loan Tracker",
    f4_desc: "Track money owed vs receivable and monitor scheduled repayments easily.",
    widget_income: "Income",
    widget_expense: "Expense",
    widget_offline: "Offline Storage",
    widget_protected: "100% Protected",
    footer_text: "© 2026 Xarji | خەرجی. All rights reserved."
  },

  ar: {
    subtitle: "تطبيق إدارة المصاريف والميزانية الشخصية الذكي",
    description: "تتبع مصاريفك، مدخولك، وديونك بكل سهولة وبأعلى مستويات الخصوصية والأمان. يعمل بالكامل بدون إنترنت!",
    download_android: "تحميل لأنظمة أندرويد (APK)",
    android_subtext: "نسخة APK • تحميل مباشر",
    ios_button: "لأجهزة آيفون (iOS)",
    ios_subtext: "App Store",
    ios_badge: "قريباً",
    spec_offline: "100% بدون إنترنت",
    spec_secure: "محمي برمز PIN",
    f1_title: "100% بدون إنترنت وخاص",
    f1_desc: "جميع بياناتك المالية تبقى بأمان على هاتفك فقط باستخدام قاعدة بيانات SQLite.",
    f2_title: "حماية المدخول برمز سرّي",
    f2_desc: "قفل شاشة الإيرادات والمدخول برمز PIN لحماية خصوصيتك المالية.",
    f3_title: "دعم عملات متعددة",
    f3_desc: "إدارة حساباتك بسهولة بالدينار العراقي (IQD)، الدولار (USD) واليورو (EUR).",
    f4_title: "تتبع الديون والقروض",
    f4_desc: "سجل كامل للديون المستحقة والمدفوعة ومتابعة تسديدها بانتظام.",
    widget_income: "المدخول",
    widget_expense: "المصاريف",
    widget_offline: "تخزين بدون إنترنت",
    widget_protected: "100% آمن ومحمي",
    footer_text: "© 2026 Xarji | خەرجی. جميع الحقوق محفوظة."
  }
};

document.addEventListener('DOMContentLoaded', () => {
  const languageSelect = document.getElementById('languageSelect');
  const htmlElement = document.documentElement;

  // Set Language Function
  function setLanguage(lang) {
    if (!translations[lang]) return;

    // Update RTL/LTR Direction
    if (lang === 'en') {
      htmlElement.setAttribute('dir', 'ltr');
    } else {
      htmlElement.setAttribute('dir', 'rtl');
    }

    htmlElement.setAttribute('lang', lang);

    // Update text elements with data-i18n attributes
    const elements = document.querySelectorAll('[data-i18n]');
    elements.forEach(el => {
      const key = el.getAttribute('data-i18n');
      if (translations[lang][key]) {
        el.textContent = translations[lang][key];
      }
    });

    // Store Preference
    localStorage.setItem('xarji_lang', lang);
  }

  // Event Listener for Select Dropdown
  languageSelect.addEventListener('change', (e) => {
    setLanguage(e.target.value);
  });

  // Load Saved Preference or default to 'ckb'
  const savedLang = localStorage.getItem('xarji_lang') || 'ckb';
  languageSelect.value = savedLang;
  setLanguage(savedLang);

  // Subtle Mouse Tilt effect on Hero Card
  const heroCard = document.querySelector('.hero-card');
  if (heroCard && window.innerWidth > 768) {
    document.addEventListener('mousemove', (e) => {
      const xAxis = (window.innerWidth / 2 - e.pageX) / 45;
      const yAxis = (window.innerHeight / 2 - e.pageY) / 45;
      heroCard.style.transform = `rotateY(${xAxis}deg) rotateX(${yAxis}deg)`;
    });
  }
});
