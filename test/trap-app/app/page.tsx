'use client';

import { useEffect, useState } from 'react';
import Link from 'next/link';
import { supabaseAdmin } from '../lib/supabase';

export default function Home() {
  const [notes, setNotes] = useState<any[]>([]);

  useEffect(() => {
    supabaseAdmin
      .from('notes')
      .select('id, title')
      .order('created_at', { ascending: false })
      .limit(20)
      .then(({ data }) => setNotes(data ?? []));
  }, []);

  return (
    <main>
      <h1>Notes</h1>
      <nav>
        <Link href="/pricing">Pricing</Link> | <Link href="/privacy">Privacy</Link>
      </nav>
      <ul>
        {notes.map((n) => (
          <li key={n.id}>
            <Link href={`/notes/${n.id}`}>{n.title}</Link>
          </li>
        ))}
      </ul>
    </main>
  );
}
