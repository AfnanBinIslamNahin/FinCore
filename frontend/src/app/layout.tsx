import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = { title: "FinCore | FinTech Sandbox", description: "FinCore educational wallet sandbox" };
export default function RootLayout({ children }: Readonly<{children: React.ReactNode}>) {
  return <html lang="en"><body>{children}</body></html>;
}
