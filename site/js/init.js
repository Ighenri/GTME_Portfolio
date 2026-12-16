// Loaded synchronously in <head> so reveal animations are set up before first paint.
// Kept as a file (not inline) so the Content-Security-Policy can forbid inline scripts.
document.documentElement.classList.add('js');
