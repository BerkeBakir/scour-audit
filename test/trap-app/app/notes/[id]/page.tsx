import { supabase } from '../../../lib/supabase';

export default async function NotePage({ params }: { params: { id: string } }) {
  const { data: note } = await supabase.from('notes').select('*').eq('id', params.id).single();

  if (!note) return <p>Note not found.</p>;

  return (
    <article>
      <h1>{note.title}</h1>
      <div dangerouslySetInnerHTML={{ __html: note.content }} />
    </article>
  );
}
