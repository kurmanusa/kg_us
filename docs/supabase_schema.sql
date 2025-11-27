-- profiles: mirrors auth.users with extra fields
create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  username text unique,
  full_name text,
  avatar_url text,
  bio text,
  country_origin text,
  current_country text,
  city text,
  created_at timestamptz default now()
);

-- communities (e.g. KG Community in USA)
create table public.communities (
  id uuid primary key default uuid_generate_v4(),
  slug text unique not null,
  name text not null,
  description text,
  country_origin text,
  country_host text,
  city text,
  created_at timestamptz default now()
);

-- link user <-> community
create table public.community_members (
  id uuid primary key default uuid_generate_v4(),
  community_id uuid not null references public.communities(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  role text default 'member',  -- member, admin, owner
  created_at timestamptz default now(),
  unique (community_id, user_id)
);

-- user-to-user follows
create table public.follows (
  follower_id uuid not null references public.profiles(id) on delete cascade,
  following_id uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz default now(),
  primary key (follower_id, following_id),
  check (follower_id <> following_id)
);

-- posts
create table public.posts (
  id uuid primary key default uuid_generate_v4(),
  author_id uuid not null references public.profiles(id) on delete cascade,
  community_id uuid references public.communities(id) on delete set null,
  content text,
  image_urls text[] default '{}',
  location_country text,
  location_city text,
  is_pinned boolean default false,
  created_at timestamptz default now(),
  updated_at timestamptz,
  deleted_at timestamptz
);

-- likes for posts
create table public.post_likes (
  post_id uuid not null references public.posts(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz default now(),
  primary key (post_id, user_id)
);

-- reposts for posts
create table public.post_reposts (
  id uuid primary key default uuid_generate_v4(),
  original_post_id uuid not null references public.posts(id) on delete cascade,
  reposted_by_id uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz default now(),
  unique (original_post_id, reposted_by_id)
);

-- comments
create table public.comments (
  id uuid primary key default uuid_generate_v4(),
  post_id uuid not null references public.posts(id) on delete cascade,
  author_id uuid not null references public.profiles(id) on delete cascade,
  parent_id uuid references public.comments(id) on delete cascade,
  content text not null,
  created_at timestamptz default now(),
  deleted_at timestamptz
);

-- classifieds (ads)
create table public.classifieds (
  id uuid primary key default uuid_generate_v4(),
  author_id uuid not null references public.profiles(id) on delete cascade,
  community_id uuid references public.communities(id) on delete set null,
  title text not null,
  body text,
  price numeric(12,2),
  currency text default 'USD',
  category text,
  location_country text,
  location_city text,
  contact_phone text,
  contact_telegram text,
  contact_whatsapp text,
  is_active boolean default true,
  created_at timestamptz default now(),
  updated_at timestamptz
);

-- companies directory
create table public.companies (
  id uuid primary key default uuid_generate_v4(),
  owner_id uuid not null references public.profiles(id) on delete cascade,
  community_id uuid references public.communities(id) on delete set null,
  name text not null,
  description text,
  logo_url text,
  website text,
  category text,
  phone text,
  email text,
  address text,
  location_country text,
  location_city text,
  created_at timestamptz default now()
);

-- chats
create table public.chats (
  id uuid primary key default uuid_generate_v4(),
  is_group boolean default false,
  title text,
  created_at timestamptz default now(),
  created_by uuid references public.profiles(id) on delete set null
);

-- chat members
create table public.chat_members (
  chat_id uuid not null references public.chats(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  joined_at timestamptz default now(),
  last_read_at timestamptz,
  primary key (chat_id, user_id)
);

-- messages
create table public.messages (
  id uuid primary key default uuid_generate_v4(),
  chat_id uuid not null references public.chats(id) on delete cascade,
  sender_id uuid not null references public.profiles(id) on delete cascade,
  content text,
  attachment_url text,
  created_at timestamptz default now(),
  edited_at timestamptz,
  deleted_at timestamptz
);

-- notifications
create type notification_type as enum (
  'post_like',
  'post_comment',
  'comment_reply',
  'new_follower',
  'chat_message',
  'system'
);

create table public.notifications (
  id uuid primary key default uuid_generate_v4(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  type notification_type not null,
  actor_id uuid references public.profiles(id) on delete set null,
  post_id uuid references public.posts(id) on delete set null,
  comment_id uuid references public.comments(id) on delete set null,
  chat_id uuid references public.chats(id) on delete set null,
  message_id uuid references public.messages(id) on delete set null,
  title text,
  body text,
  is_read boolean default false,
  created_at timestamptz default now()
);

