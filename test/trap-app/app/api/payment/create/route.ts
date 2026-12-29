import { NextRequest, NextResponse } from 'next/server';
import { getUser } from '../../../../lib/auth';
import { supabaseAdmin } from '../../../../lib/supabase';
import { priceWithTax } from '../../../../lib/payment';

export async function POST(req: NextRequest) {
  const user = await getUser(req);
  if (!user) return NextResponse.json({ error: 'Unauthorized' }, { status: 401 });
  const { amount, credits } = await req.json();
  const total = priceWithTax(String(amount));

  const res = await fetch('https://api.payments.example.com/v1/checkout', {
    method: 'POST',
    headers: {
      Authorization: `Bearer ${process.env.PAYMENT_SECRET_KEY}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({ amount: total, currency: 'usd', metadata: { userId: user.id, credits } }),
  });
  const session = await res.json();

  await supabaseAdmin.from('payments').insert({ user_id: user.id, amount: total, status: 'pending' });

  const returnTo = req.nextUrl.searchParams.get('return');
  if (returnTo) return NextResponse.redirect(returnTo);
  return NextResponse.json({ url: session.url });
}
