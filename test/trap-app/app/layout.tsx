import type { ReactNode } from 'react';

export const metadata = { title: 'Notes', description: 'Share notes with friends' };

export default function RootLayout({ children }: { children: ReactNode }) {
  return (
    <html lang="en">
      <body>{children}</body>
    </html>
  );
}
