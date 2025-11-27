# Fix: Infinite Recursion in Chat Members RLS Policy

## Problem
When trying to open a chat, you get this error:
```
Failed to open chat: Exception: Failed to get or create chat: PostgrestException(message: infinite recursion detected in policy for relation "chat_members", code: 42P17)
```

This happens because the RLS (Row Level Security) policy for `chat_members` is checking membership by querying `chat_members` itself, creating an infinite loop.

## Solution

### Step 1: Open Supabase Dashboard
1. Go to your Supabase project dashboard
2. Click on "SQL Editor" in the left sidebar

### Step 2: Apply the Fix
1. Open the file `docs/rls_policies_fixed.sql` in this project
2. Copy the entire contents of that file
3. Paste it into the SQL Editor in Supabase
4. Click "Run" to execute

### What the Fix Does

The fix creates a **SECURITY DEFINER** function that bypasses RLS when checking chat membership. This prevents the infinite recursion because:

1. **Helper Function**: `user_is_chat_member()` uses `SECURITY DEFINER`, which executes with the function creator's privileges and bypasses RLS checks
2. **Split Policies**: The `chat_members` SELECT policy is split into two:
   - One for viewing your own membership (direct check, no recursion)
   - One for viewing other members (uses the helper function, no recursion)
3. **Safe Checks**: All other policies use the helper function or direct checks that don't cause recursion

### After Applying

After running the SQL script:
- ✅ The infinite recursion error should be fixed
- ✅ Users can create and view chats
- ✅ Users can see chat members
- ✅ Users can send messages
- ✅ All RLS policies are properly secured

### Verification

Try opening a chat again. The error should be gone and chats should work normally.

### Important Notes

- The script will **drop existing policies** for chats, chat_members, and messages before creating new ones
- This is safe - it's just removing the broken policies and replacing them with correct ones
- Your data is **not affected** - only the security policies are changed

