-- ============================================
-- RLS POLICIES FOR SUPABASE - FIXED VERSION 2
-- ============================================
-- This file fixes the infinite recursion issue in chat_members
-- by using SECURITY DEFINER functions to bypass RLS checks
-- ============================================
-- VERSION 2: Safely removes ALL existing policies before creating new ones
-- ============================================

-- ============================================
-- STEP 1: DROP ALL EXISTING POLICIES (Safe removal)
-- ============================================
-- This removes ALL policies for these tables, regardless of name

-- Drop all policies for chats table
DO $$ 
DECLARE
    r RECORD;
BEGIN
    FOR r IN (SELECT policyname FROM pg_policies WHERE tablename = 'chats' AND schemaname = 'public') 
    LOOP
        EXECUTE 'DROP POLICY IF EXISTS ' || quote_ident(r.policyname) || ' ON public.chats';
    END LOOP;
END $$;

-- Drop all policies for chat_members table
DO $$ 
DECLARE
    r RECORD;
BEGIN
    FOR r IN (SELECT policyname FROM pg_policies WHERE tablename = 'chat_members' AND schemaname = 'public') 
    LOOP
        EXECUTE 'DROP POLICY IF EXISTS ' || quote_ident(r.policyname) || ' ON public.chat_members';
    END LOOP;
END $$;

-- Drop all policies for messages table
DO $$ 
DECLARE
    r RECORD;
BEGIN
    FOR r IN (SELECT policyname FROM pg_policies WHERE tablename = 'messages' AND schemaname = 'public') 
    LOOP
        EXECUTE 'DROP POLICY IF EXISTS ' || quote_ident(r.policyname) || ' ON public.messages';
    END LOOP;
END $$;

-- ============================================
-- STEP 2: DROP OLD HELPER FUNCTION (if exists)
-- ============================================
DROP FUNCTION IF EXISTS public.user_is_chat_member(uuid);

-- ============================================
-- STEP 3: CREATE HELPER FUNCTION (bypasses RLS)
-- ============================================
-- This function checks if a user is a member of a chat
-- It uses SECURITY DEFINER to bypass RLS, preventing recursion

CREATE OR REPLACE FUNCTION public.user_is_chat_member(p_chat_id uuid)
RETURNS boolean
LANGUAGE sql
SECURITY DEFINER
SET search_path = public
STABLE
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.chat_members
    WHERE chat_id = p_chat_id
    AND user_id = auth.uid()
  );
$$;

-- ============================================
-- STEP 4: ENABLE RLS (if not already enabled)
-- ============================================

ALTER TABLE public.chats ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.chat_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.messages ENABLE ROW LEVEL SECURITY;

-- ============================================
-- STEP 5: CREATE POLICIES FOR CHATS
-- ============================================

-- Users can view chats where they are members
CREATE POLICY "Users can view chats they are members of"
  ON public.chats FOR SELECT
  USING (public.user_is_chat_member(id));

-- Users can create chats
CREATE POLICY "Users can create chats"
  ON public.chats FOR INSERT
  WITH CHECK (
    created_by = auth.uid() OR created_by IS NULL
  );

-- ============================================
-- STEP 6: CREATE POLICIES FOR CHAT_MEMBERS
-- ============================================

-- CRITICAL: Split into two policies to avoid recursion
-- Policy 1: Users can see their own membership records (direct check, no recursion)
CREATE POLICY "Users can view own chat membership"
  ON public.chat_members FOR SELECT
  USING (user_id = auth.uid());

-- Policy 2: Users can see other members in chats they belong to
-- Uses the SECURITY DEFINER function which bypasses RLS, preventing recursion
CREATE POLICY "Users can view members of their chats"
  ON public.chat_members FOR SELECT
  USING (public.user_is_chat_member(chat_id));

-- Users can insert memberships (when creating chat or being added)
CREATE POLICY "Users can insert chat memberships"
  ON public.chat_members FOR INSERT
  WITH CHECK (
    -- User can add themselves
    user_id = auth.uid()
    OR
    -- User created the chat and is adding others
    EXISTS (
      SELECT 1 FROM public.chats
      WHERE chats.id = chat_id
      AND chats.created_by = auth.uid()
    )
  );

-- Users can update their own membership (e.g., update last_read_at)
CREATE POLICY "Users can update own membership"
  ON public.chat_members FOR UPDATE
  USING (user_id = auth.uid())
  WITH CHECK (user_id = auth.uid());

-- Users can delete their own membership (leave chat)
CREATE POLICY "Users can delete own membership"
  ON public.chat_members FOR DELETE
  USING (user_id = auth.uid());

-- ============================================
-- STEP 7: CREATE POLICIES FOR MESSAGES
-- ============================================

-- Users can view messages in chats they are members of
CREATE POLICY "Users can view messages in their chats"
  ON public.messages FOR SELECT
  USING (public.user_is_chat_member(chat_id));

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

-- Users can delete their own messages (soft delete via deleted_at)
CREATE POLICY "Users can delete own messages"
  ON public.messages FOR UPDATE
  USING (sender_id = auth.uid())
  WITH CHECK (sender_id = auth.uid());

-- ============================================
-- SUCCESS MESSAGE
-- ============================================
-- All policies have been created successfully!
-- Try opening a chat now - the infinite recursion error should be fixed.
-- ============================================

