import type { Metadata } from "next";
import { Inter, Fraunces } from "next/font/google";
import "./globals.css";
import { Navbar } from "@/components/Navbar";
import { Footer } from "@/components/Footer";
import { fetchMe } from "@/lib/api";

const inter = Inter({
  subsets: ["latin"],
  variable: "--font-inter",
  display: "swap",
});

const fraunces = Fraunces({
  subsets: ["latin"],
  variable: "--font-fraunces",
  display: "swap",
  axes: ["SOFT", "WONK"],
});

export const metadata: Metadata = {
  title: "Foodie — Trendy restaurants, curated from TikTok and Reels.",
  description:
    "An editorial map of the cafés and restaurants going viral in your city. Curated from TikTok, Instagram Reels and YouTube Shorts.",
  openGraph: {
    title: "Foodie — Trendy restaurants, curated from social.",
    description:
      "An editorial map of the cafés and restaurants going viral in your city.",
    type: "website",
  },
};

export default async function RootLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  const me = await fetchMe();

  return (
    <html lang="en" className={`${inter.variable} ${fraunces.variable}`}>
      <body className="min-h-screen flex flex-col">
        <Navbar user={me} />
        <main className="flex-1">{children}</main>
        <Footer />
      </body>
    </html>
  );
}
