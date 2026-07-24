import type { Metadata, Viewport } from "next";
import "../src/styles/index.css";

export const metadata: Metadata = {
  metadataBase: new URL(process.env.NEXT_PUBLIC_SITE_URL ?? "https://shafiq-nashuha.vercel.app"),
  title: "Shafiq & Nashuha - Jemputan Perkahwinan | 30 Ogos 2026",
  description:
    "Anda dijemput ke Majlis Perkahwinan Mohamad Shafiq dan Fatin Nashuha pada 30 Ogos 2026 di Kuarters Bomba dan Penyelamat Jengka, Pahang.",
  icons: { icon: "/favicon.svg" },
  openGraph: {
    title: "Shafiq & Nashuha - Jemputan Perkahwinan",
    description: "Ahad, 30 Ogos 2026 - Kuarters Bomba dan Penyelamat Jengka, Pahang.",
    type: "website",
    images: [{ url: "/Main Page.png" }],
  },
  robots: { index: false, follow: false },
};

export const viewport: Viewport = {
  width: "device-width",
  initialScale: 1,
  themeColor: "#51613f",
};

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return (
    <html lang="ms">
      <body>{children}</body>
    </html>
  );
}
