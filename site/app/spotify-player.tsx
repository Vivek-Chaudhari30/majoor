"use client";

import { useState } from "react";

// The official Spotify player for one track. It loads only after a click, so
// the page itself still sets no cookies and contacts no one but Vercel; once
// loaded, the player is Spotify's (its own cookies and terms). Visitors who
// aren't signed in to Spotify hear a 30-second preview.

const TRACK_ID = "0uMZbmAAgOhdMrv25iPEH6"; // "Goth" by Sidewalks and Skeletons
const TITLE = "Goth";
const ARTIST = "Sidewalks and Skeletons";

export function SpotifyPlayer() {
  const [loaded, setLoaded] = useState(false);

  if (loaded) {
    return (
      <iframe
        title={`${TITLE} by ${ARTIST} on Spotify`}
        src={`https://open.spotify.com/embed/track/${TRACK_ID}?utm_source=generator&theme=0`}
        width="100%"
        height="152"
        allow="autoplay; clipboard-write; encrypted-media; fullscreen; picture-in-picture"
        loading="lazy"
        className="block rounded-[14px] border-0"
      />
    );
  }

  return (
    <button
      type="button"
      onClick={() => setLoaded(true)}
      className="group flex h-[152px] w-full items-center gap-4 rounded-[14px] bg-[#1f1e1c] p-4 text-left text-white transition hover:bg-[#2a2826]"
    >
      <span className="flex h-[120px] w-[120px] shrink-0 items-center justify-center rounded-[10px] bg-[radial-gradient(circle_at_50%_70%,#f4a6ff_0%,#9b3fb5_35%,#14051c_80%)]">
        <svg viewBox="0 0 24 24" className="h-10 w-10 text-white/90 transition group-hover:scale-110" fill="currentColor" aria-hidden>
          <path d="M8 5.5v13a1 1 0 0 0 1.5.86l10-6.5a1 1 0 0 0 0-1.72l-10-6.5A1 1 0 0 0 8 5.5Z" />
        </svg>
      </span>
      <span className="min-w-0">
        <span className="block text-[12px] font-semibold uppercase tracking-wider text-white/50">Our soundtrack</span>
        <span className="mt-1 block truncate text-[22px] font-bold leading-tight">{TITLE}</span>
        <span className="block truncate text-[14px] text-white/65">{ARTIST}</span>
        <span className="mt-3 inline-flex items-center gap-1.5 rounded-full bg-[#1ed760] px-3 py-1 text-[12.5px] font-bold text-black">
          <SpotifyGlyph />
          Play on Spotify
        </span>
      </span>
    </button>
  );
}

function SpotifyGlyph() {
  return (
    <svg viewBox="0 0 24 24" className="h-3.5 w-3.5" fill="currentColor" aria-hidden>
      <path d="M12 2a10 10 0 1 0 0 20 10 10 0 0 0 0-20Zm4.6 14.4a.62.62 0 0 1-.86.2c-2.35-1.43-5.3-1.76-8.79-.96a.62.62 0 1 1-.28-1.21c3.81-.87 7.08-.5 9.72 1.11.3.18.39.57.21.86Zm1.23-2.73a.78.78 0 0 1-1.07.26c-2.69-1.65-6.79-2.13-9.97-1.17a.78.78 0 1 1-.45-1.49c3.63-1.1 8.15-.57 11.24 1.33.36.22.48.7.25 1.07Zm.1-2.85C14.7 8.9 9.38 8.73 6.3 9.66a.94.94 0 1 1-.54-1.8c3.53-1.07 9.42-.86 13.13 1.34a.94.94 0 0 1-.96 1.62Z" />
    </svg>
  );
}
