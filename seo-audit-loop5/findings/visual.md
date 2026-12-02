# Visual audit loop 5 (majoor.vercel.app)
Visual 92, Images 94 (loop4: 91 / 93).
- FOUC: pass. One inline <style> (~61KB) in <head>, no stylesheet links; theme script is synchronous in <head> before <body>, so .dark applies before first paint. Dark not screenshot-able with allowed scripts.
- ATF screenshots (home, features, compare, docs-install; desktop+mobile) in screenshots/: H1 and CTA visible, no overlap, no visible horizontal overflow, fonts render.
- Images: alt, width/height, lazy, sizes OK. og:image present on 9 pages (home and /docs have cache-busting query, others not).
- Low: compare "Open an issue" ~21px tall (unchanged); 357KB HTML due to inlined CSS.
- Not run live: mobile menu open/Esc, DOM overflow, CLS, 24px target measurement, contrast sampling, dark screenshots (no interactive script allowed).
