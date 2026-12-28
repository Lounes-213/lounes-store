import 'package:flutter/material.dart';

enum StoreLang {
  en('en', 'EN', TextDirection.ltr),
  fr('fr', 'FR', TextDirection.ltr),
  ar('ar', 'AR', TextDirection.rtl);

  const StoreLang(this.code, this.label, this.direction);
  final String code;
  final String label;
  final TextDirection direction;

  Locale get locale => Locale(code);

  static StoreLang fromCode(String? code) =>
      StoreLang.values.firstWhere((l) => l.code == code, orElse: () => en);
}

class StoreStrings {
  const StoreStrings._(this.lang);
  final StoreLang lang;

  static StoreStrings of(StoreLang lang) => StoreStrings._(lang);

  String _p(String en, String fr, String ar) => switch (lang) {
        StoreLang.en => en,
        StoreLang.fr => fr,
        StoreLang.ar => ar,
      };

  String get appTitle => 'Lns .dev Store';
  String get developerName => 'Lns .dev';
  String get searchHint => _p(
        'Search apps & tools',
        'Rechercher des applications',
        'ابحث عن التطبيقات والأدوات',
      );

  // Category chips (Play Store style)
  String get catForYou => _p('For you', 'Pour vous', 'لك');
  String get catFitness => _p('Fitness', 'Fitness', 'اللياقة');
  String get catBooks => _p('Books', 'Livres', 'الكتب');
  String get catApps => _p('Apps', 'Applis', 'التطبيقات');

  // Sections
  String get featuredTitle => _p('Recommended for you', 'Recommandé pour vous', 'موصى به لك');
  String get allAppsTitle => _p('Apps by Lns .dev', 'Applications de Lns .dev', 'تطبيقات Lns .dev');
  String get updatesReadyTitle => _p('Updates available', 'Mises à jour disponibles', 'تحديثات متوفرة');
  String get aboutApp => _p('About this app', 'À propos de cette appli', 'لمحة عن هذا التطبيق');
  String get whatsNew => _p('What’s new', 'Nouveautés', 'ما الجديد');

  // Buttons & actions
  String get download => _p('Download', 'Télécharger', 'تحميل');
  String get install => _p('Install', 'Installer', 'تثبيت');
  String get update => _p('Update', 'Mettre à jour', 'تحديث');
  String get open => _p('Open', 'Ouvrir', 'فتح');
  String get openWebApp => _p('Open web app', 'Ouvrir l’appli web', 'فتح تطبيق الويب');
  String get comingSoon => _p('Soon', 'Bientôt', 'قريباً');
  String get downloading => _p('Downloading', 'Téléchargement', 'جارٍ التحميل');
  String get checkUpdates => _p('Check for updates', 'Rechercher des MAJ', 'التحقق من التحديثات');
  String get addApp => _p('Add GitHub app', 'Ajouter une appli GitHub', 'إضافة تطبيق من GitHub');
  String get autoScan => _p('Scan GitHub repos', 'Scanner mes dépôts GitHub', 'فحص مستودعات GitHub');
  String get getStoreApk => _p('Download Store APK', 'Télécharger l’APK du Store', 'تحميل APK المتجر');
  String get clearCache => _p('Clear APK cache', 'Vider le cache APK', 'مسح ذاكرة APK');
  String get cacheCleared => _p('APK cache cleared', 'Cache APK vidé', 'تم مسح ملفات APK المؤقتة');
  String get darkMode => _p('Dark theme', 'Thème sombre', 'المظهر الداكن');
  String get language => _p('Language', 'Langue', 'اللغة');
  String get shareLink => _p('Link copied', 'Lien copié', 'تم نسخ الرابط');
  String get remove => _p('Remove', 'Retirer', 'إزالة');
  String get cancel => _p('Cancel', 'Annuler', 'إلغاء');
  String get save => _p('Save', 'Enregistrer', 'حفظ');
  String get openSettings => _p('Open settings', 'Ouvrir paramètres', 'فتح الإعدادات');

  // Stats
  String get downloads => _p('Downloads', 'Téléch.', 'التحميلات');
  String get size => _p('Size', 'Taille', 'الحجم');
  String get version => _p('Version', 'Version', 'الإصدار');
  String get installed => _p('Installed', 'Installée', 'مثبّت');
  String get updateAvailable => _p('Update available', 'MAJ disponible', 'تحديث متاح');
  String get containsNoAds => _p('No ads · Fast & free', 'Sans pub · Rapide et gratuit', 'بدون إعلانات · سريع ومجاني');

  // Dialogs
  String get permissionNeededTitle => _p(
        'Allow installing apps',
        'Autoriser l’installation',
        'السماح بتثبيت التطبيقات',
      );
  String get permissionNeededBody => _p(
        'Enable "Install unknown apps" for Lns .dev Store to install and update APKs directly.',
        'Activez « Installer des applis inconnues » pour Lns .dev Store afin d’installer et mettre à jour les APK.',
        'فعّل خيار «تثبيت التطبيقات غير المعروفة» لتطبيق Lns .dev Store لتثبيت وتحديث الملفات مباشرة.',
      );
  String get addAppTitle => _p(
        'Add GitHub Release Repo',
        'Ajouter un dépôt GitHub',
        'إضافة مستودع GitHub',
      );
  String get noResults => _p('No apps match your search', 'Aucune application trouvée', 'لا توجد تطبيقات مطابقة');
  String get installViaStoreTitle => _p(
        'Get Lns .dev Store',
        'Installer via Lns .dev Store',
        'التحميل عبر Lns .dev Store',
      );
  String installViaStoreBody(String appName) => _p(
        'To install $appName and receive automatic updates, install Lns .dev Store. Your download is starting automatically…',
        'Pour installer $appName et recevoir les mises à jour automatiques, installe Lns .dev Store. Le téléchargement démarre automatiquement…',
        'لتثبيت $appName والحصول على التحديثات التلقائية، ثبّت متجر Lns .dev Store. بدأ التحميل تلقائياً…',
      );
  String get downloadNowBtn => _p(
        'Download again',
        'Télécharger à nouveau',
        'إعادة التحميل',
      );
  String get okBtn => _p('OK', 'OK', 'حسناً');
}
