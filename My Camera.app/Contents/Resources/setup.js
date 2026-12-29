// Is profile ka download folder set karta hai aur app ka URL deta hai (?helper=log tabhi jab setting lagi ho)
ObjC.import('Foundation');
function run([prefsPath, photos, page, running]) {
  const raw = $.NSString.stringWithContentsOfFileEncodingError(prefsPath, $.NSUTF8StringEncoding, null);
  const text = ObjC.unwrap(raw);
  const url = ObjC.unwrap($.NSURL.fileURLWithPath(page).absoluteString);
  let prefs = {};
  if (text) { try { prefs = JSON.parse(text); } catch (e) { return url; } }
  if (running === '0') {
    prefs.download = { ...prefs.download, default_directory: photos, directory_upgrade: true, prompt_for_download: false };
    prefs.download_bubble = { ...prefs.download_bubble, partial_view_enabled: false };
    // Lagatar kai photos save hone dein; warna Chrome doosri file ko rok deta hai (sirf is app ka profile)
    prefs.profile = { ...prefs.profile };
    prefs.profile.default_content_setting_values = { ...prefs.profile.default_content_setting_values, automatic_downloads: 1 };
    // Camera aur mic ki permission hamesha ke liye (sirf is profile ki local files); warna Chrome har baar poochhta hai
    const saved = prefs.profile.content_settings ?? {}, exceptions = { ...saved.exceptions };
    for (const kind of ['media_stream_camera', 'media_stream_mic'])
      exceptions[kind] = { ...exceptions[kind], 'file:///*,*': { setting: 1, last_modified: '0' } };
    prefs.profile.content_settings = { ...saved, exceptions };
    $(JSON.stringify(prefs)).writeToFileAtomicallyEncodingError(prefsPath, true, $.NSUTF8StringEncoding, null);
  }
  return prefs.download?.default_directory === photos ? url + '?helper=log' : url;
}
