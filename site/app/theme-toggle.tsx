"use client";

// Flips between light and dark and remembers the choice. The first paint is
// handled by the inline script in layout.tsx, so this only runs on click.
// Both icons are rendered and CSS shows the right one, which keeps the server
// and client markup identical.
export function ThemeToggle() {
  function toggle() {
    const dark = !document.documentElement.classList.contains("dark");
    document.documentElement.classList.toggle("dark", dark);
    try {
      localStorage.setItem("theme", dark ? "dark" : "light");
    } catch {}
  }

  return (
    <button
      type="button"
      onClick={toggle}
      aria-label="Toggle light and dark theme"
      title="Toggle theme"
      className="flex h-8 w-8 items-center justify-center rounded-md text-fg/65 hover:bg-fg/[0.06] hover:text-fg"
    >
      {/* moon, shown in light mode */}
      <svg viewBox="0 0 24 24" className="h-[17px] w-[17px] dark:hidden" fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round" aria-hidden>
        <path d="M21 12.8A9 9 0 1 1 11.2 3a7 7 0 0 0 9.8 9.8Z" />
      </svg>
      {/* sun, shown in dark mode */}
      <svg viewBox="0 0 24 24" className="hidden h-[17px] w-[17px] dark:block" fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round" aria-hidden>
        <path d="M12 16a4 4 0 1 0 0-8 4 4 0 0 0 0 8Zm0-14v2m0 16v2M4.9 4.9l1.4 1.4m11.4 11.4 1.4 1.4M2 12h2m16 0h2M4.9 19.1l1.4-1.4m11.4-11.4 1.4-1.4" />
      </svg>
    </button>
  );
}
