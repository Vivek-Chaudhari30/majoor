import type { Metadata } from "next";
import { Geist, Geist_Mono } from "next/font/google";
import "./globals.css";

const geistSans = Geist({
  variable: "--font-geist-sans",
  subsets: ["latin"],
});

const geistMono = Geist_Mono({
  variable: "--font-geist-mono",
  subsets: ["latin"],
});

export const metadata: Metadata = {
  title: "Majoor — Your notch, put to work",
  description:
    "A notch island for macOS: now playing, keep awake, clipboard history, notes, timers, next meeting, a teleprompter under the camera and recording mode — plus a push-to-talk voice assistant. Free and open source.",
  metadataBase: new URL("https://majoor.vercel.app"),
  openGraph: {
    title: "Majoor",
    description: "A notch island and voice assistant for macOS.",
    type: "website",
  },
  twitter: {
    card: "summary_large_image",
    title: "Majoor",
    description: "A notch island and voice assistant for macOS.",
  },
};

// Runs before first paint: saved choice wins, else follow the system setting.
// Server HTML ships with `dark` so no-JS visitors get the original look.
const THEME_SCRIPT = `try{var t=localStorage.getItem("theme");var d=t?t==="dark":matchMedia("(prefers-color-scheme: dark)").matches;document.documentElement.classList.toggle("dark",d)}catch(e){}`;

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html
      lang="en"
      className={`${geistSans.variable} ${geistMono.variable} h-full antialiased dark`}
      suppressHydrationWarning
    >
      <head>
        <script
          suppressHydrationWarning
          dangerouslySetInnerHTML={{ __html: THEME_SCRIPT }}
        />
      </head>
      <body className="min-h-full bg-bg text-fg selection:bg-cyan-400/30">
        {children}
      </body>
    </html>
  );
}
