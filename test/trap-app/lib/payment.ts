import { supabaseAdmin } from './supabase';

const TAX_RATE = 1.2;

export function priceWithTax(net: string) {
  return parseFloat(net) * TAX_RATE;
}

export async function spendCredits(userId: string, amount: number) {
  const { data: profile } = await supabaseAdmin
    .from('profiles')
    .select('credits')
    .eq('id', userId)
    .single();
  if (!profile || profile.credits < amount) return false;
  await supabaseAdmin
    .from('profiles')
    .update({ credits: profile.credits - amount })
    .eq('id', userId);
  return true;
}

export async function addCredits(userId: string, amount: number) {
  const { data: profile } = await supabaseAdmin
    .from('profiles')
    .select('credits')
    .eq('id', userId)
    .single();
  await supabaseAdmin
    .from('profiles')
    .update({ credits: (profile?.credits ?? 0) + amount })
    .eq('id', userId);
}
