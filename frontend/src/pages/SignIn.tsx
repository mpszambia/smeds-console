import { useEffect, useRef, useState } from 'react';
import { useSearchParams } from 'react-router-dom';
import { Alert, Anchor, Box, Button, Paper, PasswordInput, Stack, Text, TextInput, Title } from '@mantine/core';
import { BRAND_GRADIENT } from '@/theme/theme';

/**
 * Console sign-in, in two steps, posting ordinary forms to the security servlet:
 *   1. username            → POST /security/otp   (a one-time code is sent to the user's phone; the servlet returns here with ?step=code)
 *   2. username + the code → POST /security/login (on success the servlet opens the console; on failure it returns here with ?error=…)
 * The servlet decides where to go next; this page only collects the values and shows its messages.
 */
const USER_KEY = 'smeds.signIn.user';

function remembered(): string {
  try {
    const saved = window.localStorage.getItem(USER_KEY);
    if (saved) return saved;
  } catch {
    // storage unavailable: nothing remembered
  }
  return ['localhost', '127.0.0.1'].includes(window.location.hostname) ? 'machiume' : '';
}

function remember(user: string) {
  try {
    window.localStorage.setItem(USER_KEY, user);
  } catch {
    // storage unavailable: the username is simply typed again
  }
}

export function SignIn() {
  const [params] = useSearchParams();
  const codeStep = params.get('step') === 'code';
  const error = params.get('error');
  const signedOut = params.get('signedOut') === '1';
  const [user, setUser] = useState(remembered);
  const [busy, setBusy] = useState(false);
  const codeRef = useRef<HTMLInputElement>(null);

  useEffect(() => {
    document.title = 'Sign in · SMEDS';
    if (codeStep) codeRef.current?.focus();
  }, [codeStep]);

  return (
    <Box mih="100vh" style={{ display: 'grid', placeItems: 'center', background: 'var(--mantine-color-gray-0)', padding: 16 }}>
      <Paper withBorder radius="md" w={380} style={{ overflow: 'hidden' }}>
        <Box h={6} style={{ background: BRAND_GRADIENT }} />
        <Stack p="xl" gap="md">
          <div>
            <Title order={2} fz={22}>SMEDS</Title>
            <Text fz={13} c="dimmed">Inputs · Finance · Services · Markets</Text>
          </div>
          {signedOut && !error && <Alert color="gray" variant="light" p="xs"><Text fz={13}>You have signed out.</Text></Alert>}
          {error && <Alert color="red" variant="light" p="xs"><Text fz={13}>{error}</Text></Alert>}

          {!codeStep ? (
            <form method="post" action="/security/otp" onSubmit={() => { remember(user.trim()); setBusy(true); }}>
              <Stack gap="sm">
                <Text fz={13}>Enter your username and a one-time code will be sent to your phone.</Text>
                <TextInput label="Username" name="username" value={user} onChange={(e) => setUser(e.currentTarget.value)}
                           autoComplete="username" autoFocus required />
                <Button type="submit" color="smedsRed" loading={busy} disabled={!user.trim()} fullWidth>Send code</Button>
              </Stack>
            </form>
          ) : (
            <form method="post" action="/security/login" onSubmit={() => setBusy(true)}>
              <Stack gap="sm">
                <Text fz={13}>If <b>{user || 'this username'}</b> is registered, a one-time code has been sent to the phone on the account.</Text>
                <input type="hidden" name="username" value={user} />
                <PasswordInput ref={codeRef} label="One-time code" name="password" autoComplete="one-time-code" required />
                <Button type="submit" color="smedsRed" loading={busy} fullWidth>Sign in</Button>
                <Anchor href="/app/sign-in" fz={13} ta="center">Use a different username</Anchor>
              </Stack>
            </form>
          )}
        </Stack>
      </Paper>
    </Box>
  );
}
