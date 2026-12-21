import { Badge, Paper, SimpleGrid, Stack, Text, UnstyledButton } from '@mantine/core';
import { Link, useParams } from 'react-router-dom';
import { useMenu } from '@/api/menu';
import { useSession } from '@/api/session';
import { Page, PageHeader } from '@/components/Page';
import { findModule, sidebarSections, slugOf } from '@/shell/menuModel';
import { reactApplicationFor } from '../registry';

/** A module's Home: the applications the user's role opens in this module, grouped as in the side menu. */
export function HomeApp() {
  const { module: code } = useParams();
  const menu = useMenu();
  const session = useSession();
  const module = findModule(menu.data, code);
  const first = session.data?.fullName?.split(' ')[0];
  const sections = module ? sidebarSections({ ...module, applications: module.applications.filter((a) => slugOf(a.name) !== 'home') }) : [];
  return (
    <Page>
      <PageHeader title={first ? `Welcome, ${first}` : 'Welcome'}
                  description={module ? `${module.name}${session.data ? ` · ${session.data.roleName} · ${session.data.organizationName}` : ''}` : undefined} />
      <Stack gap="lg" style={{ flex: '0 0 auto' }}>
        {sections.map((s, i) => (
          <Stack key={s.heading ?? i} gap={8}>
            {s.heading && <Text fz={11} fw={700} tt="uppercase" c="dimmed" style={{ letterSpacing: '0.06em' }}>{s.heading}</Text>}
            <SimpleGrid cols={{ base: 1, sm: 2, md: 3, xl: 4 }} spacing={12} verticalSpacing={12}>
              {s.applications.map((a) => {
                const ported = !!module && !!reactApplicationFor(module.code, slugOf(a.name));
                return (
                  <UnstyledButton key={a.id} component={Link} to={`/${module!.code}/${slugOf(a.name)}`}>
                    <Paper withBorder p="sm" radius="md" h="100%" style={{ transition: 'border-color 120ms' }}
                           onMouseEnter={(e) => { e.currentTarget.style.borderColor = '#0B2530'; }}
                           onMouseLeave={(e) => { e.currentTarget.style.borderColor = ''; }}>
                      <Text fw={600} fz={14} c="dark.8">{a.name}{!ported && <Badge ml={8} size="xs" variant="light" color="gray">legacy</Badge>}</Text>
                      {a.description && <Text fz={12.5} c="dimmed" mt={4} lineClamp={2}>{a.description}</Text>}
                    </Paper>
                  </UnstyledButton>
                );
              })}
            </SimpleGrid>
          </Stack>
        ))}
        {menu.isLoading && <Text c="dimmed" fz={13}>Loading…</Text>}
      </Stack>
    </Page>
  );
}
