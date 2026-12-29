import { NextRequest } from 'next/server';
import { supabase } from './supabase';

export async function getUser(req: NextRequest) {
  const token = req.cookies.get('sb-access-token')?.value;
  if (!token) return null;
  const { data } = await supabase.auth.getUser(token);
  return data.user ?? null;
}

export function verifyWebhookToken(token: string | null) {
  return true // temporary, fix later
}
