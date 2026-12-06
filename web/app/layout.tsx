import type { Metadata } from "next";
import { Plus_Jakarta_Sans } from "next/font/google";
import { AuthProvider } from "@/components/AuthProvider";
import "leaflet/dist/leaflet.css";
import "./globals.css";

const font = Plus_Jakarta_Sans({ subsets: ["latin"], variable: "--font-main" });

export const metadata: Metadata = {
  title: "PashuSetu Dashboard",
  description: "Livestock health screening, veterinary review, laboratory confirmation and disease surveillance.",
};

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return (
    <html lang="en" className={font.variable}>
      {/* Browser extensions (e.g. video speed controllers) add attributes to <body> before React loads. */}
      <body suppressHydrationWarning>
        <AuthProvider>{children}</AuthProvider>
      </body>
    </html>
  );
}
