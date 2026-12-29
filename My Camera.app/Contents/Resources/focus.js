// My Camera ki window screen par khuli ho to use hi saamne laata hai ("focused"), warna "none"
ObjC.import('AppKit');
ObjC.bindFunction('CGWindowListCopyWindowInfo', ['id', ['uint32', 'uint32']]);
function run([pid, dry]) {
  pid = Number(pid);
  const windows = ObjC.deepUnwrap($.CGWindowListCopyWindowInfo(1 | 16, 0)) || []; // sirf jo screen par hain
  const mine = windows.filter(w => w.kCGWindowOwnerPID === pid && w.kCGWindowLayer === 0
    && w.kCGWindowBounds.Width > 300 && w.kCGWindowBounds.Height > 300);
  if (dry) return String(mine.length);
  if (!mine.length) return 'none';
  const app = $.NSRunningApplication.runningApplicationWithProcessIdentifier(pid);
  return app.activateWithOptions(2) ? 'focused' : 'none'; // 2 = doosri apps ke upar
}
