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
