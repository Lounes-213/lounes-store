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

  String get appTitle => 'LOUNES STORE';
  String get subtitle => _p(
        'Personal Android App Store',
        'Mon Store Android Personnel',
        'متجر تطبيقات أندرويد الشخصي',
      );
  String get liveBadge => _p('LIVE SYNC', 'SYNC LIVE', 'مزامنة حية');

  // Bottom tabs
  String get tabStore => _p('STORE', 'STORE', 'المتجر');
  String get tabUpdates => _p('UPDATES', 'MAJ', 'التحديثات');
  String get tabMyApps => _p('MY APPS', 'MES APPS', 'تطبيقاتي');
  String get tabSettings => _p('SETTINGS', 'RÉGLAGES', 'الإعدادات');

  // Actions
  String get install => _p('INSTALL', 'INSTALLER', 'تثبيت');
  String get update => _p('UPDATE', 'METTRE À JOUR', 'تحديث');
  String get open => _p('OPEN', 'OUVRIR', 'فتح');
  String get downloading => _p('DOWNLOADING', 'TÉLÉCHARGEMENT', 'جارٍ التحميل');
  String get checkNow => _p('CHECK UPDATES', 'VÉRIFIER MAJ', 'فحص التحديثات');
  String get addApp => _p('ADD APP', 'AJOUTER APP', 'إضافة تطبيق');
  String get autoScan => _p('AUTO-SCAN GITHUB', 'SCANNER GITHUB', 'فحص GitHub');
  String get updateAll => _p('UPDATE ALL', 'TOUT METTRE À JOUR', 'تحديث الكل');
  String get remove => _p('REMOVE', 'RETIRER', 'إزالة');
  String get cancel => _p('CANCEL', 'ANNULER', 'إلغاء');
  String get save => _p('SAVE', 'ENREGISTRER', 'حفظ');
  String get close => _p('CLOSE', 'FERMER', 'إغلاق');
  String get copyLink => _p('COPY LINK', 'COPIER LIEN', 'نسخ الرابط');

  // States
  String get upToDate => _p('UP TO DATE', 'À JOUR', 'محدّث');
  String get updateAvailable =>
      _p('UPDATE AVAILABLE', 'MISE À JOUR DISPO', 'تحديث متوفر');
  String get installedBadge => _p('INSTALLED', 'INSTALLÉ', 'مثبّت');
  String get newBadge => _p('NEW', 'NOUVEAU', 'جديد');
  String get allUpToDateTitle => _p(
        'Everything is up to date!',
        'Tout est à jour !',
        'جميع تطبيقاتك محدّثة!',
      );
  String get allUpToDateBody => _p(
        'Tap CHECK UPDATES anytime to fetch the latest GitHub Releases in real time.',
        'Appuie sur VÉRIFIER MAJ pour consulter tes dernières Releases GitHub en temps réel.',
        'اضغط على فحص التحديثات للتحقق من آخر إصدارات GitHub مباشرة.',
      );
  String get searchHint => _p(
        'Search apps or repos…',
        'Rechercher une app ou repo…',
        'ابحث عن تطبيق أو مستودع…',
      );
  String get featuredLabel => _p('FEATURED APP', 'À LA UNE', 'تطبيق مميز');
  String get changelogTitle =>
      _p('WHAT’S NEW', 'NOUVEAUTÉS', 'ما الجديد');
  String get versionHistory =>
      _p('VERSION HISTORY', 'HISTORIQUE', 'سجل الإصدارات');
  String get downloadsLabel => _p('DOWNLOADS', 'TÉLÉCH.', 'التحميلات');
  String get sizeLabel => _p('SIZE', 'TAILLE', 'الحجم');
  String get latestLabel => _p('LATEST', 'DERNIÈRE', 'الأحدث');
  String get installedLabel => _p('INSTALLED', 'INSTALLÉE', 'المثبّتة');
  String get permissionNeededTitle => _p(
        'Allow installing apps',
        'Autoriser l’installation',
        'السماح بتثبيت التطبيقات',
      );
  String get permissionNeededBody => _p(
        'Enable "Install unknown apps" for Lounes Store so you can install and update your APKs directly.',
        'Active « Installer des applis inconnues » pour Lounes Store afin d’installer et mettre à jour tes APK.',
        'فعّل خيار "تثبيت التطبيقات غير المعروفة" لمتجر Lounes Store لتتمكن من تثبيت وتحديث ملفات APK مباشرة.',
      );
  String get openSettings => _p('OPEN SETTINGS', 'OUVRIR RÉGLAGES', 'فتح الإعدادات');
  String get noAppsInstalled => _p(
        'No tracked apps installed yet',
        'Aucune app suivie installée',
        'لا توجد تطبيقات متتبّعة مثبّتة بعد',
      );
  String get addAppDialogTitle => _p(
        'Add GitHub Release Repo',
        'Ajouter un repo GitHub Release',
        'إضافة مستودع إصدارات GitHub',
      );
  String get darkTheme => _p('Dark Theme', 'Thème sombre', 'الوضع الداكن');
  String get githubOwner =>
      _p('GitHub Username', 'Nom GitHub', 'اسم مستخدم GitHub');
  String get clearCache =>
      _p('CLEAR APK CACHE', 'VIDER CACHE APK', 'مسح ذاكرة APK');
  String get cacheCleared =>
      _p('APK cache cleared', 'Cache APK vidé', 'تم مسح ملفات APK المؤقتة');
  String get remoteRegistry =>
      _p('Remote apps.json URL (optional)', 'URL apps.json distant (optionnel)', 'رابط ملف apps.json عن بُعد (اختياري)');
  String get syncFromRegistry =>
      _p('SYNC REGISTRY', 'SYNC REGISTRE', 'مزامنة القائمة');
}
