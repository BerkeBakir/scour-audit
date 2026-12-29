import { createClient } from '@supabase/supabase-js';

const supabase = createClient(
  process.env.NEXT_PUBLIC_SUPABASE_URL!,
  process.env.SUPABASE_SERVICE_ROLE_KEY!
);

async function main() {
  const { data, error } = await supabase.auth.admin.createUser({
    email: 'admin@notes.app',
    password: 'admin123',
    email_confirm: true,
  });
  if (error) throw error;

  await supabase.from('profiles').insert({
    id: data.user.id,
    email: 'admin@notes.app',
    role: 'admin',
    credits: 1000,
  });
  console.log('Seeded admin user');
}

main();
