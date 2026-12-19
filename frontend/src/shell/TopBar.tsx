import { ActionIcon, Box, Menu, Text, UnstyledButton } from '@mantine/core';
import { spotlight } from '@mantine/spotlight';
import { IconBell, IconChevronDown, IconExternalLink, IconLogout, IconSearch } from '@tabler/icons-react';
import { NavLink } from 'react-router-dom';
import type { MenuModule } from '@/api/menu';
import type { Session } from '@/api/session';
import { BRAND_GRADIENT } from '@/theme/theme';
import classes from './Shell.module.css';

interface Props {
  modules: MenuModule[];
  session?: Session;
}

export function TopBar({ modules, session }: Props) {
  const initials = (session?.fullName ?? '?')
    .split(/\s+/)
    .map((p) => p[0])
    .slice(0, 2)
    .join('')
    .toUpperCase();

  return (
    <header className={classes.topBar}>
      <NavLink to="/" className={classes.brand} aria-label="SMEDS home">
        <Box className={classes.logo} style={{ background: BRAND_GRADIENT }} aria-hidden />
        <Text fw={700} fz={15} c="white" lts={0.3}>SMEDS</Text>
      </NavLink>

      <nav aria-label="Modules" className={classes.moduleTabs}>
        {modules.map((m) => (
          <NavLink key={m.code} to={`/${m.code}`} title={m.name}
                   className={({ isActive }) => (isActive ? `${classes.moduleTab} ${classes.moduleTabActive}` : classes.moduleTab)}>
            {m.shortName}
          </NavLink>
        ))}
      </nav>

      <UnstyledButton className={classes.search} onClick={() => spotlight.open()} aria-label="Search or jump to an application">
        <IconSearch size={15} stroke={2} aria-hidden />
        <span className={classes.searchText}>Search or jump to…</span>
        <span className={classes.kbd}>Ctrl K</span>
      </UnstyledButton>

      <ActionIcon variant="subtle" color="gray.0" size={40} aria-label="Approvals waiting">
        <IconBell size={19} stroke={1.8} />
      </ActionIcon>

      <Menu position="bottom-end" width={260} shadow="md">
        <Menu.Target>
          <UnstyledButton className={classes.user} aria-label="User menu">
            <span className={classes.avatar}>{initials}</span>
            <Text fz={13} fw={600} c="white" visibleFrom="lg">{session?.fullName ?? ''}</Text>
            <IconChevronDown size={14} color="#B9C7CE" aria-hidden />
          </UnstyledButton>
        </Menu.Target>
        <Menu.Dropdown>
          <Menu.Label>
            {session?.roleName}
            {session?.organizationName ? ` · ${session.organizationName}` : ''}
          </Menu.Label>
          <Menu.Item leftSection={<IconExternalLink size={15} />} component="a" href="/restricted/application.jsp">
            Open the legacy console
          </Menu.Item>
          <Menu.Divider />
          <Menu.Item leftSection={<IconLogout size={15} />} component="a" href="/endSession.jsp" color="smedsRed">
            Sign out
          </Menu.Item>
        </Menu.Dropdown>
      </Menu>
    </header>
  );
}
