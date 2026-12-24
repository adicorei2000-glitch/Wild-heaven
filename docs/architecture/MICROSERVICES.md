# Microservices: why not

Wild Haven is built by one person, with one database and low traffic. Splitting it into services
would add deployment, network and consistency work without a benefit: booking rules need one
transactional database. The only separate pieces are Supabase Edge Functions, used where a secret
key or an external API is needed (Stripe, Resend).
