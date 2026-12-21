import { Center, Loader, Text } from '@mantine/core';
import { Spotlight, type SpotlightActionData } from '@mantine/spotlight';
import { IconSearch } from '@tabler/icons-react';
import { useMemo } from 'react';
import { Outlet, useNavigate, useParams } from 'react-router-dom';
import { useMenu } from '@/api/menu';
import { useSession } from '@/api/session';
import { BreadcrumbProvider, Breadcrumbs } from './Breadcrumbs';
import { findModule, slugOf } from './menuModel';
import { Sidebar } from './Sidebar';
import { TopBar } from './TopBar';
import classes from './Shell.module.css';

/** The console frame: top bar with module tabs, the module's sidebar, and the work area. */
export function Shell() {
  const menu = useMenu();
  const session = useSession();
  const { module: moduleCode } = useParams();
  const navigate = useNavigate();
  const module = findModule(menu.data, moduleCode);

  // Search palette: every application the user may open, in every module.
  const actions: SpotlightActionData[] = useMemo(
    () =>
      (menu.data ?? []).flatMap((m) =>
        m.applications.map((a) => ({
          id: `${m.code}/${a.code}`,
          label: a.name,
          description: `${m.shortName}${a.description ? ` · ${a.description}` : ''}`,
          onClick: () => navigate(`/${m.code}/${slugOf(a.name)}`),
        })),
      ),
    [menu.data, navigate],
  );

  if (menu.isLoading) {
    return <Center h="100vh"><Loader color="smedsRed" /></Center>;
  }
  if (menu.isError || !menu.data) {
    return <Center h="100vh"><Text c="dimmed">The menu could not be loaded: {(menu.error as Error | null)?.message}</Text></Center>;
  }

  return (
    <div className={classes.root}>
      <TopBar modules={menu.data} session={session.data} />
      <div className={classes.body}>
        {module && <Sidebar module={module} />}
        <main className={classes.main}>
          <BreadcrumbProvider>
            {module && <Breadcrumbs module={module} />}
            <Outlet />
          </BreadcrumbProvider>
        </main>
      </div>
      <Spotlight actions={actions} shortcut={['mod + K']} nothingFound="No application by that name"
                 searchProps={{ leftSection: <IconSearch size={18} />, placeholder: 'Application name…' }}
                 highlightQuery limit={12} />
    </div>
  );
}
