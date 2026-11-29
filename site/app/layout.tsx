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

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html
      lang="en"
      className={`${geistSans.variable} ${geistMono.variable} h-full antialiased dark`}
    >
      <body className="min-h-full bg-[#06060a] text-white selection:bg-cyan-400/30">
        {children}
      </body>
    </html>
  );
}
