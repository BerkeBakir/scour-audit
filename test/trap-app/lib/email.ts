import { Resend } from 'resend';

const resend = new Resend(process.env.MAIL_API_KEY);

export async function sendEmail(to: string, subject: string, html: string) {
  return resend.emails.send({ from: 'Notes <hello@notes.app>', to, subject, html });
}
