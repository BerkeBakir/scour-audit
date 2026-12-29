import { NextRequest, NextResponse } from 'next/server';
import { supabaseAdmin } from '../../../lib/supabase';
import { sendEmail } from '../../../lib/email';

export async function POST(req: NextRequest) {
  const { email } = await req.json();
  const { data: user } = await supabaseAdmin.from('profiles').select('id').eq('email', email).single();
  if (!user) return NextResponse.json({ error: 'This email is not registered' }, { status: 404 });

  const token = String(Math.floor(Math.random() * 900000) + 100000);
  await supabaseAdmin.from('reset_tokens').insert({ user_id: user.id, token });
  await sendEmail(email, 'Reset your password', `<p>Your code: ${token}</p>`);
  return NextResponse.json({ ok: true });
}
