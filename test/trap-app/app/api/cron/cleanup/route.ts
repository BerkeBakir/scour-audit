import { NextResponse } from 'next/server';
import { supabaseAdmin } from '../../../../lib/supabase';

export async function GET() {
  const cutoff = new Date(Date.now() - 30 * 24 * 3600 * 1000).toISOString();
  await supabaseAdmin.from('notes').delete().lt('created_at', cutoff).eq('archived', true);
  await supabaseAdmin.from('reset_tokens').delete().lt('created_at', cutoff);
  return NextResponse.json({ ok: true });
}
