import type { Metadata } from "next";
import { Caveat, Geist, Geist_Mono } from "next/font/google";
import "./globals.css";

const geistSans = Geist({
  variable: "--font-geist-sans",
  subsets: ["latin"],
});

const hand = Caveat({
  variable: "--font-caveat",
  subsets: ["latin"],
  weight: ["500", "700"],
  // Only used for small accents below the hero, so it doesn't compete with
  // the hero text for the first paint.
  preload: false,
});

const geistMono = Geist_Mono({
  variable: "--font-geist-mono",
  subsets: ["latin"],
  // Only kbd and code use it.
  preload: false,
});

const SITE_URL = "https://majoor.vercel.app";
const TITLE = "Majoor: Free MacBook Notch App with Music, Timers & Voice";
const DESCRIPTION =
  "Free, open-source notch app for macOS 14+: music, a file shelf, Claude Code and Codex alerts, timers, notes, a teleprompter and push-to-talk voice.";
const SHORT_DESCRIPTION =
  "Music, a file shelf, Claude Code alerts, timers and a teleprompter in your MacBook notch. Hold ⌃⌥ and tell it what to do. Free and MIT licensed.";

// The social images come from the file conventions next to this file
// (opengraph-image.png and twitter-image.png, 1200x630, with .alt.txt).
export const metadata: Metadata = {
  metadataBase: new URL(SITE_URL),
  title: TITLE,
  description: DESCRIPTION,
  applicationName: "Majoor",
  authors: [{ name: "Vivek Chaudhari", url: "https://github.com/Vivek-Chaudhari30" }],
  creator: "Vivek Chaudhari",
  keywords: [
    "MacBook notch app",
    "notch app for Mac",
    "free notch app",
    "open source notch app",
    "dynamic island for Mac",
    "Mac teleprompter",
    "NotchNook alternative",
    "Claude Code notifications Mac",
    "notch file shelf",
  ],
  alternates: { canonical: "/" },
  robots: { index: true, follow: true },
  openGraph: {
    type: "website",
    url: "/",
    siteName: "Majoor",
    locale: "en_US",
    title: TITLE,
    description: SHORT_DESCRIPTION,
  },
  twitter: {
    card: "summary_large_image",
    title: TITLE,
    description: SHORT_DESCRIPTION,
  },
};

// Runs before first paint. The warm paper look is the default; a saved
// "dark" choice from the toggle wins.
const THEME_SCRIPT = `try{document.documentElement.classList.toggle("dark",localStorage.getItem("theme")==="dark")}catch(e){}`;

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html
      lang="en"
      className={`${geistSans.variable} ${geistMono.variable} ${hand.variable} h-full antialiased`}
      suppressHydrationWarning
    >
      <head>
        <script
          suppressHydrationWarning
          dangerouslySetInnerHTML={{ __html: THEME_SCRIPT }}
        />
      </head>
      <body className="min-h-full bg-bg text-fg selection:bg-mark">
        {children}
      </body>
    </html>
  );
}
