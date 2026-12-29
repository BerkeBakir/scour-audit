import { NextRequest, NextResponse } from 'next/server';
import { sendEmail } from '../../../lib/email';

export async function POST(req: NextRequest) {
  const { to, subject, message } = await req.json();
  await sendEmail(to, subject, `<p>${message}</p>`);
  return NextResponse.json({ ok: true });
}
