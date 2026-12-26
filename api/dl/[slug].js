const REPO_MAP = {
  store: 'Lounes-213/lounes-store',
  gymy: 'Lounes-213/gymy-releases',
  elib: 'Lounes-213/elib-releases',
};

export default async function handler(req, res) {
  const slug = String(req.query.slug || 'store')
    .toLowerCase()
    .replace(/[^a-z0-9]/g, '');
  const repo = REPO_MAP[slug];
  if (!repo) {
    res.status(404).send('Not found');
    return;
  }

  try {
    const apiRes = await fetch(
      `https://api.github.com/repos/${repo}/releases/latest`,
      {
        headers: {
          Accept: 'application/vnd.github+json',
          'User-Agent': 'LnsDevStore/1.0',
        },
      }
    );
    if (!apiRes.ok) {
      res.status(502).send('Download temporarily unavailable');
      return;
    }
    const release = await apiRes.json();
    const apk = (release.assets || []).find((a) =>
      String(a.name || '').toLowerCase().endsWith('.apk')
    );
    if (!apk || !apk.browser_download_url) {
      res.status(404).send('APK not found');
      return;
    }

    // 302 redirect avoids Vercel's 4.5MB serverless body limit and streams full APK at CDN speed
    res.setHeader('Cache-Control', 'public, max-age=120');
    res.redirect(302, apk.browser_download_url);
  } catch {
    res.status(500).send('Server error');
  }
}
