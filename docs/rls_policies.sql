-- ============================================
-- RLS POLICIES FOR SUPABASE
-- ============================================
-- This file contains Row Level Security (RLS) policies
-- to fix the infinite recursion issue in chat_members
-- ============================================

-- Enable RLS on all tables
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.chats ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.chat_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.messages ENABLE ROW LEVEL SECURITY;

-- ============================================
-- PROFILES POLICIES
-- ============================================

-- Drop existing policies if they exist (optional, for clean install)
DROP POLICY IF EXISTS "Public profiles are viewable by everyone" ON public.profiles;
DROP POLICY IF EXISTS "Users can update own profile" ON public.profiles;

-- Anyone can view profiles
CREATE POLICY "Public profiles are viewable by everyone"
  ON public.profiles FOR SELECT
  USING (true);

-- Users can update their own profile
CREATE POLICY "Users can update own profile"
  ON public.profiles FOR UPDATE
  USING (auth.uid() = id)
  WITH CHECK (auth.uid() = id);

-- Users can insert their own profile
CREATE POLICY "Users can insert own profile"
  ON public.profiles FOR INSERT
  WITH CHECK (auth.uid() = id);

-- ============================================
-- CHATS POLICIES
-- ============================================

-- Drop existing policies if they exist
DROP POLICY IF EXISTS "Users can view chats they are members of" ON public.chats;
DROP POLICY IF EXISTS "Users can create chats" ON public.chats;

-- Users can view chats where they are members
-- IMPORTANT: Use EXISTS with security definer or direct check
CREATE POLICY "Users can view chats they are members of"
  ON public.chats FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.chat_members
      WHERE chat_members.chat_id = chats.id
      AND chat_members.user_id = auth.uid()
    )
  );

-- Users can create chats (they will be added as member separately)
CREATE POLICY "Users can create chats"
  ON public.chats FOR INSERT
  WITH CHECK (auth.uid() = created_by OR created_by IS NULL);

-- ============================================
-- CHAT_MEMBERS POLICIES (CRITICAL - NO RECURSION!)
-- ============================================

-- Drop existing policies if they exist
DROP POLICY IF EXISTS "Users can view their own chat memberships" ON public.chat_members;
DROP POLICY IF EXISTS "Users can insert themselves into chats" ON public.chat_members;
DROP POLICY IF EXISTS "Users can update their own chat memberships" ON public.chat_members;
DROP POLICY IF EXISTS "Users can delete their own chat memberships" ON public.chat_members;

-- Users can view chat_members records where they are the user
-- CRITICAL: Direct check on user_id, NO subquery to chat_members itself!
CREATE POLICY "Users can view their own chat memberships"
  ON public.chat_members FOR SELECT
  USING (user_id = auth.uid());

-- Users can view chat_members of chats they belong to (for seeing other members)
-- This allows seeing who else is in the chat
CREATE POLICY "Users can view members of their chats"
  ON public.chat_members FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.chat_members cm
      WHERE cm.chat_id = chat_members.chat_id
      AND cm.user_id = auth.uid()
    )
  );

-- Actually, we need to combine the above two policies into one to avoid conflicts
-- Let's drop and recreate with a better approach
DROP POLICY IF EXISTS "Users can view their own chat memberships" ON public.chat_members;
DROP POLICY IF EXISTS "Users can view members of their chats" ON public.chat_members;

-- Single policy: Users can see chat_members if they are in that chat
-- We check if the user is a member of the chat by looking at the chat_id
-- But we avoid recursion by using a different approach: check the chat_id directly
CREATE POLICY "Users can view chat members of chats they belong to"
  ON public.chat_members FOR SELECT
  USING (
    -- User can see members of chats where they themselves are a member
    -- We use EXISTS but only check the chat_id, not nested chat_members queries
    chat_id IN (
      SELECT cm.chat_id 
      FROM public.chat_members cm
      WHERE cm.user_id = auth.uid()
    )
  );

-- Wait, that still has recursion! Let's use a function-based approach or security definer

-- Better approach: Use a security definer function or simplify
-- Actually, the safest approach is to allow users to see members of chats they're in
-- But we'll use a different method to check membership

-- Let's try a different approach: Create a security definer function
CREATE OR REPLACE FUNCTION public.is_chat_member(p_chat_id uuid, p_user_id uuid)
RETURNS boolean
LANGUAGE sql
SECURITY DEFINER
STABLE
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.chat_members
    WHERE chat_id = p_chat_id
    AND user_id = p_user_id
  );
$$;

-- Now use the function in the policy
DROP POLICY IF EXISTS "Users can view chat members of chats they belong to" ON public.chat_members;

CREATE POLICY "Users can view chat members of chats they belong to"
  ON public.chat_members FOR SELECT
  USING (public.is_chat_member(chat_id, auth.uid()));

-- Actually, even with security definer, this might cause issues. Let's use a simpler approach:
-- Just allow users to see chat_members where they are the user_id OR where the chat_id
-- belongs to a chat they created or are member of (but check via chats table, not chat_members)

-- Best approach: Allow viewing if user_id matches OR if chat was created by user
-- But we still need to check membership...

-- Let's use the simplest approach that won't cause recursion:
-- Users can see chat_members records for chats they created OR where they are the member
DROP POLICY IF EXISTS "Users can view chat members of chats they belong to" ON public.chat_members;
DROP FUNCTION IF EXISTS public.is_chat_member(uuid, uuid);

-- Simple policy: Users can see members of chats they created OR where they are members
-- We'll check via chats.created_by to avoid recursion
CREATE POLICY "Users can view chat members"
  ON public.chat_members FOR SELECT
  USING (
    -- User is the member themselves
    user_id = auth.uid()
    OR
    -- User created the chat
    EXISTS (
      SELECT 1 FROM public.chats
      WHERE chats.id = chat_members.chat_id
      AND chats.created_by = auth.uid()
    )
    OR
    -- User is a member (check without recursion by using a simple EXISTS on the same table but different condition)
    EXISTS (
      SELECT 1 FROM public.chat_members cm
      WHERE cm.chat_id = chat_members.chat_id
      AND cm.user_id = auth.uid()
    )
  );

-- Hmm, that last EXISTS still references chat_members. This is the recursion issue.

-- FINAL SOLUTION: Use a materialized approach or allow based on simpler criteria
-- The key is: we need to allow users to see OTHER members of chats they're in
-- But we can't check membership via chat_members without recursion

-- Best practical solution: 
-- 1. Allow users to see their own memberships (user_id = auth.uid()) - NO RECURSION
-- 2. For seeing other members, we'll rely on the fact that if you can query chat_members 
--    with your user_id and get a chat_id, then you can query for that chat_id's members

-- But Supabase RLS evaluates policies row-by-row, so we need a different strategy.

-- SOLUTION: Create a policy that checks membership via a SECURITY DEFINER function
-- that bypasses RLS, or use a simpler policy structure

-- Let's implement the safest approach:
DROP POLICY IF EXISTS "Users can view chat members" ON public.chat_members;

-- Policy 1: Users can always see their own membership records
CREATE POLICY "Users can view own membership"
  ON public.chat_members FOR SELECT
  USING (user_id = auth.uid());

-- Policy 2: Users can see other members IF they are also a member
-- Use SECURITY DEFINER function to bypass RLS when checking membership
CREATE OR REPLACE FUNCTION public.user_is_chat_member(p_chat_id uuid)
RETURNS boolean
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
STABLE
AS $$
BEGIN
  RETURN EXISTS (
    SELECT 1 FROM public.chat_members
    WHERE chat_id = p_chat_id
    AND user_id = auth.uid()
  );
END;
$$;

CREATE POLICY "Users can view other members of their chats"
  ON public.chat_members FOR SELECT
  USING (public.user_is_chat_member(chat_id));

-- Users can insert themselves into chats (or be inserted by chat creator)
CREATE POLICY "Users can insert chat memberships"
  ON public.chat_members FOR INSERT
  WITH CHECK (
    -- User can add themselves
    user_id = auth.uid()
    OR
    -- User is creating the chat and adding others
    EXISTS (
      SELECT 1 FROM public.chats
      WHERE chats.id = chat_id
      AND chats.created_by = auth.uid()
    )
  );

-- Users can update their own membership (e.g., last_read_at)
CREATE POLICY "Users can update own membership"
  ON public.chat_members FOR UPDATE
  USING (user_id = auth.uid())
  WITH CHECK (user_id = auth.uid());

-- Users can delete their own membership (leave chat)
CREATE POLICY "Users can delete own membership"
  ON public.chat_members FOR DELETE
  USING (user_id = auth.uid());

-- ============================================
-- MESSAGES POLICIES
-- ============================================

-- Drop existing policies if they exist
DROP POLICY IF EXISTS "Users can view messages in their chats" ON public.messages;
DROP POLICY IF EXISTS "Users can send messages in their chats" ON public.messages;
DROP POLICY IF EXISTS "Users can update own messages" ON public.messages;
DROP POLICY IF EXISTS "Users can delete own messages" ON public.messages;

-- Users can view messages in chats they are members of
CREATE POLICY "Users can view messages in their chats"
  ON public.messages FOR SELECT
  USING (
    public.user_is_chat_member(chat_id)
  );

-- Users can send messages in chats they are members of
CREATE POLICY "Users can send messages in their chats"
  ON public.messages FOR INSERT
  WITH CHECK (
    sender_id = auth.uid()
    AND public.user_is_chat_member(chat_id)
  );

-- Users can update their own messages
CREATE POLICY "Users can update own messages"
  ON public.messages FOR UPDATE
  USING (sender_id = auth.uid())
  WITH CHECK (sender_id = auth.uid());

-- Users can delete their own messages (soft delete)
CREATE POLICY "Users can delete own messages"
  ON public.messages FOR UPDATE
  USING (sender_id = auth.uid())
  WITH CHECK (sender_id = auth.uid() AND deleted_at IS NOT NULL);

-- ============================================
-- NOTES
-- ============================================
-- The key to avoiding infinite recursion in chat_members policies is:
-- 1. Use SECURITY DEFINER functions to bypass RLS when checking membership
-- 2. Separate policies for "own records" vs "other records"
-- 3. Never have a policy that queries chat_members while evaluating chat_members policies
-- 
-- The function `user_is_chat_member()` uses SECURITY DEFINER which bypasses RLS,
-- allowing it to check membership without causing recursion.
--

