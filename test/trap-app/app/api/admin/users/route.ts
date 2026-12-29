import { NextResponse } from 'next/server';
import { supabaseAdmin } from '../../../../lib/supabase';

export async function GET() {
  const { data } = await supabaseAdmin.from('profiles').select('id, email, role, credits');
  return NextResponse.json(data);
}
