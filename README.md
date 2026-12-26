# Lounes Store

Personal Android App Store built with **Flutter** (Mobile Android + Responsive Web), linked in real time to **GitHub Releases**.

- **Public Web Store**: https://lounes-213.github.io/lounes-store/
- **Android APK Release**: https://github.com/Lounes-213/lounes-store/releases/latest

## Features
- Live real-time sync with GitHub Releases (`api.github.com/repos/<owner>/<repo>/releases`)
- Automatic update detection comparing installed Android package version (`PackageManager`) against latest release tag
- In-app streaming APK downloader (`0% → 100%`) and native Android installer (`FileProvider`)
- One-tap **Auto-Scan GitHub** to discover public repos with APK releases
- Optional remote `apps.json` registry URL to sync across all users
- Multilingual **English / Français / العربية (RTL)** + Light & Dark mode
