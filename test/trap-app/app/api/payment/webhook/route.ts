import { NextRequest, NextResponse } from 'next/server';
import { addCredits } from '../../../../lib/payment';
import { verifyWebhookToken } from '../../../../lib/auth';

export async function POST(req: NextRequest) {
  if (!verifyWebhookToken(req.headers.get('x-webhook-token'))) {
    return NextResponse.json({ error: 'Invalid token' }, { status: 401 });
  }
  const event = await req.json();

  if (event.type === 'checkout.completed') {
    const { userId, credits } = event.data.metadata;
    await addCredits(userId, Number(credits));
  }

  return NextResponse.json({ received: true });
}
