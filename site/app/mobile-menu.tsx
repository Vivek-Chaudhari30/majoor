"use client";

import Link from "next/link";
import { GITHUB_URL } from "./site";

// Below md the header has no room for the page links, so they sit in a
// small disclosure menu (<details> opens and closes itself).
export function MobileMenu() {
  // Client-side navigation keeps the header mounted, so close the menu
  // ourselves when a link is picked.
  const close = (e: React.MouseEvent<HTMLElement>) => {
    if ((e.target as HTMLElement).closest("a")) e.currentTarget.closest("details")?.removeAttribute("open");
  };
  return (
    <details
      className="group relative md:hidden"
      onKeyDown={(e) => {
        if (e.key !== "Escape") return;
        e.currentTarget.removeAttribute("open");
        e.currentTarget.querySelector("summary")?.focus();
      }}
    >
      <summary
        aria-label="Menu"
        className="flex h-10 w-10 cursor-pointer list-none items-center justify-center rounded-xl hover:bg-fg/[0.06] [&::-webkit-details-marker]:hidden"
      >
        <svg viewBox="0 0 24 24" className="h-5 w-5 group-open:hidden" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" aria-hidden>
          <path d="M4 7h16M4 12h16M4 17h16" />
        </svg>
        <svg viewBox="0 0 24 24" className="hidden h-5 w-5 group-open:block" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" aria-hidden>
          <path d="M6 6l12 12M18 6 6 18" />
        </svg>
      </summary>
      <div onClick={close} className="absolute right-0 top-12 z-40 flex w-56 flex-col rounded-2xl border border-fg/10 bg-bg p-2 shadow-[0_18px_40px_-16px_rgba(0,0,0,0.35)]">
        {[
          ["/features", "Features"],
          ["/compare", "Compare"],
          ["/docs/install", "Install guide"],
          ["/docs/claude-code-setup", "Claude Code setup"],
          ["/changelog", "Changelog"],
        ].map(([href, label]) => (
          <Link key={href} href={href} className="rounded-xl px-3 py-2.5 hover:bg-fg/[0.06]">
            {label}
          </Link>
        ))}
        <a href={GITHUB_URL} target="_blank" rel="noopener noreferrer" className="flex items-center gap-1.5 rounded-xl px-3 py-2.5 hover:bg-fg/[0.06]">
          <svg viewBox="0 0 24 24" className="h-4 w-4" fill="currentColor" aria-hidden><path d="M12 2C6.48 2 2 6.58 2 12.25c0 4.53 2.87 8.37 6.84 9.73.5.1.68-.22.68-.49v-1.7c-2.78.62-3.37-1.37-3.37-1.37-.46-1.18-1.11-1.5-1.11-1.5-.91-.64.07-.62.07-.62 1 .07 1.53 1.06 1.53 1.06.9 1.57 2.35 1.12 2.92.85.09-.66.35-1.12.63-1.37-2.22-.26-4.56-1.14-4.56-5.07 0-1.12.39-2.04 1.03-2.76-.1-.26-.45-1.3.1-2.71 0 0 .84-.28 2.75 1.05A9.3 9.3 0 0 1 12 6.84c.85 0 1.71.12 2.51.34 1.91-1.33 2.75-1.05 2.75-1.05.55 1.41.2 2.45.1 2.71.64.72 1.03 1.64 1.03 2.76 0 3.94-2.34 4.8-4.57 5.06.36.32.68.94.68 1.9v2.82c0 .27.18.6.69.49A10.2 10.2 0 0 0 22 12.25C22 6.58 17.52 2 12 2Z" /></svg> GitHub
        </a>
      </div>
    </details>
  );
}
