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
});

const geistMono = Geist_Mono({
  variable: "--font-geist-mono",
  subsets: ["latin"],
});

const SITE_URL = "https://majoor.vercel.app";
const TITLE = "Majoor: Free MacBook Notch App with Music, Timers & Voice";
const DESCRIPTION =
  "Free, open-source MacBook notch app for macOS 14+: now playing, clipboard history, timers and Pomodoro, notes, next meeting, a teleprompter and push-to-talk voice (hold Ctrl+Option).";
const SHORT_DESCRIPTION =
  "Music, timers, notes and a teleprompter up top. Hold ⌃⌥ and just tell it what to do. Free and MIT licensed.";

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
