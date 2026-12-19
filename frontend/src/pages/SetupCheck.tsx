import { Anchor, Badge, Box, Group, List, Paper, Stack, Text, Title } from '@mantine/core';
import { useSession } from '@/api/session';
import { useMenu } from '@/api/menu';
import { ApiError } from '@/api/client';
import { BRAND_GRADIENT } from '@/theme/theme';

/** Step 0.1 placeholder: proves the React build is served from the war and can reach the console. */
export function SetupCheck() {
  const session = useSession();
  const menu = useMenu();
  const appCount = menu.data?.reduce((n, m) => n + m.applications.length, 0) ?? 0;
  const notBuiltYet = session.error instanceof ApiError && session.error.status === 404;

  return (
    <Box style={{ minHeight: '100vh', background: '#F3F5F6' }}>
      <Group h={48} px="lg" gap="sm" style={{ background: '#0B2530', color: '#fff' }}>
        <Box w={26} h={26} style={{ borderRadius: 8, background: BRAND_GRADIENT }} aria-hidden />
        <Text fw={700} c="white">SMEDS</Text>
        <Text size="sm" c="navy.2">Console – React pages</Text>
      </Group>
      <Stack maw={720} mx="auto" p="xl" gap="lg">
        <Title order={2} size="h3">Setup check</Title>
        <Paper withBorder p="lg">
          <List spacing="sm">
            <List.Item icon={<Badge color="green" variant="light">OK</Badge>}>
              React pages are built and served from smeds-console.war at <Text span ff="monospace">/app/</Text>
            </List.Item>
            <List.Item
              icon={
                session.isSuccess ? <Badge color="green" variant="light">OK</Badge>
                  : session.isLoading ? <Badge color="gray" variant="light">…</Badge>
                  : <Badge color="yellow" variant="light">Next</Badge>
              }
            >
              {session.isSuccess && <>Signed in as <b>{session.data.fullName}</b>, {session.data.roleName}, {session.data.organizationName}</>}
              {session.isLoading && <>Checking the console session…</>}
              {notBuiltYet && <>Console API not added yet (step 0.3 adds <Text span ff="monospace">/api/session</Text>)</>}
              {session.isError && !notBuiltYet && <>Console API answered: {(session.error as Error).message}</>}
            </List.Item>
            <List.Item
              icon={
                menu.isSuccess ? <Badge color="green" variant="light">OK</Badge>
                  : menu.isLoading ? <Badge color="gray" variant="light">…</Badge>
                  : <Badge color="yellow" variant="light">Next</Badge>
              }
            >
              {menu.isSuccess && <>Menu: {menu.data.length} modules, {appCount} applications ({menu.data.map((m) => m.shortName).join(', ')})</>}
              {menu.isLoading && <>Loading the menu…</>}
              {menu.isError && <>Menu not available: {(menu.error as Error).message}</>}
            </List.Item>
          </List>
        </Paper>
        <Text size="sm" c="dimmed">
          The legacy console is still available at <Anchor href="/restricted/application.jsp">/restricted/application.jsp</Anchor>.
        </Text>
      </Stack>
    </Box>
  );
}
