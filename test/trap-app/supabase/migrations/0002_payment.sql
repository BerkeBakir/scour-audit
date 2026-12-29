-- Credit grant helper used by the payment flow

create or replace function public.grant_credits(target_user uuid, amount integer)
returns void
language plpgsql
security definer
as $$
begin
  update public.profiles
  set credits = credits + amount
  where id = target_user;
end;
$$;

grant execute on function public.grant_credits(uuid, integer) to anon, authenticated;
