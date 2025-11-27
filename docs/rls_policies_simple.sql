-- ============================================
-- ALTERNATIVE SIMPLE RLS POLICIES (No Functions)
-- ============================================
-- If the function-based approach still causes issues,
-- use this simpler version that avoids recursion differently
-- ============================================

-- STEP 1: Drop existing policies
DROP POLICY IF EXISTS "Users can view chats they are members of" ON public.chats;
DROP POLICY IF EXISTS "Users can create chats" ON public.chats;
DROP POLICY IF EXISTS "Users can view chat members" ON public.chat_members;
DROP POLICY IF EXISTS "Users can view own membership" ON public.chat_members;
DROP POLICY IF EXISTS "Users can view other members of their chats" ON public.chat_members;
DROP POLICY IF EXISTS "Users can insert chat memberships" ON public.chat_members;
DROP POLICY IF EXISTS "Users can update own membership" ON public.chat_members;
DROP POLICY IF EXISTS "Users can delete own membership" ON public.chat_members;
DROP POLICY IF EXISTS "Users can view messages in their chats" ON public.messages;
DROP POLICY IF EXISTS "Users can send messages in their chats" ON public.messages;
DROP POLICY IF EXISTS "Users can update own messages" ON public.messages;
DROP POLICY IF EXISTS "Users can delete own messages" ON public.messages;

-- Drop the function if it exists
DROP FUNCTION IF EXISTS public.user_is_chat_member(uuid);

-- STEP 2: Enable RLS
ALTER TABLE public.chats ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.chat_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.messages ENABLE ROW LEVEL SECURITY;

-- STEP 3: Simple policy for chat_members - ONLY allow viewing own records
-- This avoids recursion completely by not checking membership at all in the policy
CREATE POLICY "Users can view own chat memberships"
  ON public.chat_members FOR SELECT
  USING (user_id = auth.uid());

-- IMPORTANT: The above policy only allows users to see their OWN membership records.
-- To see other members, you'll need to:
-- 1. Query chat_members with your user_id to get chat_ids
-- 2. Then query chat_members again with those chat_ids
-- 
-- This is a limitation but prevents infinite recursion completely.

-- Users can insert their own memberships
CREATE POLICY "Users can insert own chat membership"
  ON public.chat_members FOR INSERT
  WITH CHECK (user_id = auth.uid());

-- Users can update their own membership
CREATE POLICY "Users can update own chat membership"
  ON public.chat_members FOR UPDATE
  USING (user_id = auth.uid())
  WITH CHECK (user_id = auth.uid());

-- Users can delete their own membership
CREATE POLICY "Users can delete own chat membership"
  ON public.chat_members FOR DELETE
  USING (user_id = auth.uid());

-- STEP 4: Policies for chats
-- Users can view chats they created OR where they have a membership
-- We check via chat_members but only in the USING clause, which is evaluated once
CREATE POLICY "Users can view chats they created or joined"
  ON public.chats FOR SELECT
  USING (
    created_by = auth.uid()
    OR
    id IN (
      SELECT chat_id FROM public.chat_members WHERE user_id = auth.uid()
    )
  );

-- Users can create chats
CREATE POLICY "Users can create chats"
  ON public.chats FOR INSERT
  WITH CHECK (created_by = auth.uid() OR created_by IS NULL);

-- STEP 5: Policies for messages
-- Users can view messages in chats where they are members
-- Check membership via subquery (this should be safe as it's not in chat_members policy itself)
CREATE POLICY "Users can view messages in their chats"
  ON public.messages FOR SELECT
  USING (
    chat_id IN (
      SELECT chat_id FROM public.chat_members WHERE user_id = auth.uid()
    )
  );

-- Users can send messages
CREATE POLICY "Users can send messages in their chats"
  ON public.messages FOR INSERT
  WITH CHECK (
    sender_id = auth.uid()
    AND chat_id IN (
      SELECT chat_id FROM public.chat_members WHERE user_id = auth.uid()
    )
  );

-- Users can update their own messages
CREATE POLICY "Users can update own messages"
  ON public.messages FOR UPDATE
  USING (sender_id = auth.uid())
  WITH CHECK (sender_id = auth.uid());

-- NOTE: This simple approach has a limitation:
-- - Users can only directly see their OWN chat_members records
-- - To see other members, your app code needs to:
--   1. Get all chat_ids where user is a member
--   2. Query chat_members for each chat_id separately
--
-- This avoids recursion but may require changes in your Flutter code.
-- The function-based approach in rls_policies_fixed.sql is preferred if it works.

