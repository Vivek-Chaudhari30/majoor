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
  title: "Majoor: the super notch for your Mac",
  description:
    "Music, timers, notes and a teleprompter up top. Hold ⌃⌥ and just tell it what to do. Majoor is the super notch for your Mac: free and open source.",
  metadataBase: new URL("https://majoor.vercel.app"),
  openGraph: {
    title: "Majoor: the super notch for your Mac",
    description: "Music, timers, notes and a teleprompter up top. Hold ⌃⌥ and just tell it what to do.",
    type: "website",
  },
  twitter: {
    card: "summary_large_image",
    title: "Majoor: the super notch for your Mac",
    description: "Music, timers, notes and a teleprompter up top. Hold ⌃⌥ and just tell it what to do.",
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
