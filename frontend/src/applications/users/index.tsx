import { Anchor, Button, Group, Paper, Select, Stack, Text, TextInput } from '@mantine/core';
import { IconSearch, IconX } from '@tabler/icons-react';
import { createColumnHelper } from '@tanstack/react-table';
import { useMemo } from 'react';
import { Link, Route, Routes, useParams } from 'react-router-dom';
import { BarList, ChartPanel, MonthBars } from '@/components/Charts';
import { DataTable } from '@/components/DataTable';
import { FigureTile } from '@/components/FigureTile';
import { FilterBar, Page, PageHeader } from '@/components/Page';
import { DetailList, Figure, RecordHeader, RecordTabs } from '@/components/Record';
import { StatusChip } from '@/components/StatusChip';
import { formatDate, formatDateTime, humanize } from '@/lib/format';
import {
  AppLink, AppViews, fmtCount, pager, query, subText, useBase, useGet, useLinks, useListState,
  type Count, type MonthCount, type Page as Paged,
} from '../common';

/** Users (console and terminal accounts). Addresses: (none) dashboard · list · <id> user and its views. */
export function UsersApp() {
  return (
    <Routes>
      <Route index element={<Dashboard />} />
      <Route path="list" element={<List />} />
      <Route path=":id/*" element={<Record />} />
    </Routes>
  );
}

interface UserRow {
  id: number; name?: string; userName?: string; email?: string; phone?: string; roleId?: number; role?: string; roleType?: string;
  organizationId?: number; organization?: string; locationId?: number; location?: string; enabled: boolean; locked: boolean;
  expired: boolean; lastLogin?: string; logins: number; created?: string;
}
interface Summary {
  users: number; enabled: number; locked: number; activeMonth: number; neverSignedIn: number; byRole: Count[]; byOrganization: Count[];
  signInsByMonth: MonthCount[]; recentlyActive: UserRow[];
}

const DESCRIPTION = 'Console and terminal accounts: roles, organisations, applications and sign-ins';
const display = (u: UserRow) => u.name || u.userName || `User ${u.id}`;

function AccountChip({ u }: { u: UserRow }) {
  if (u.locked) return <StatusChip label="Locked" tone="neutral" />;
  if (!u.enabled) return <StatusChip label="Disabled" tone="neutral" />;
  if (u.expired) return <StatusChip label="Expired" tone="neutral" />;
  return <StatusChip label="Enabled" tone="good" />;
}

const col = createColumnHelper<UserRow>();

function Dashboard() {
  const base = useBase();
  const s = useGet<Summary>('/users/summary');
  const d = s.data;
  const columns = useMemo(() => [
    col.accessor((u) => display(u), { id: 'name', header: 'User', meta: { width: '26%' }, cell: (c) => <AppLink base={base} id={c.row.original.id} strong>{c.getValue()}</AppLink> }),
    col.accessor((u) => u.role ?? '–', { id: 'role', header: 'Role', meta: { width: '22%' } }),
    col.accessor((u) => u.organization ?? '–', { id: 'org', header: 'Organisation', meta: { width: '30%' } }),
    col.accessor('lastLogin', { header: 'Last sign-in', meta: { width: '20%', nowrap: true }, cell: (c) => formatDateTime(c.getValue()) }),
  ], [base]);
  return (
    <Page>
      <PageHeader title="Users" description={DESCRIPTION} beside={<AppViews name="Users" />} />
      {s.isError && <Text c="red">Could not load the dashboard: {(s.error as Error).message}</Text>}
      <div style={{ flex: '0 0 auto', display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(128px, 1fr))', gap: 12 }}>
        <FigureTile label="Users" value={fmtCount(d?.users)} note={d ? `${fmtCount(d.enabled)} enabled` : undefined} to={`${base}/list`} />
        <FigureTile label="Signed in, 30 days" value={fmtCount(d?.activeMonth)} to={`${base}/list?status=recent&sort=recent`} />
        <FigureTile label="Never signed in" value={fmtCount(d?.neverSignedIn)} />
        <FigureTile label="Locked" value={fmtCount(d?.locked)} to={`${base}/list?status=locked`} />
      </div>
      <div style={{ flex: '0 0 auto', display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(250px, 1fr))', gap: 12 }}>
        <ChartPanel title="Users by role">
          <BarList bars={d?.byRole.map((t) => ({ label: t.label, count: t.count, to: t.key ? `${base}/list?role=${t.key}` : undefined }))} max={8} otherNoun="roles" />
        </ChartPanel>
        <ChartPanel title="Users by organisation">
          <BarList bars={d?.byOrganization.map((t) => ({ label: t.label, count: t.count, to: t.key ? `${base}/list?organization=${t.key}` : undefined }))} max={8} otherNoun="organisations" />
        </ChartPanel>
        <ChartPanel title="Sign-ins by month">
          <MonthBars months={12} empty="No sign-ins in the last 12 months." points={d?.signInsByMonth.map((m) => ({ month: m.month, value: m.count }))} />
        </ChartPanel>
      </div>
      <DataTable label="Recently active" isActive={(r) => r.enabled && !r.locked} data={d?.recentlyActive ?? []} columns={columns} getRowId={(r) => String(r.id)}
                 loading={s.isLoading} footer="10 users who signed in most recently" />
    </Page>
  );
}

const STATUS = [
  { value: 'enabled', label: 'Enabled' }, { value: 'disabled', label: 'Disabled' }, { value: 'locked', label: 'Locked' },
  { value: 'recent', label: 'Signed in, 30 days' },
];

function List() {
  const { values, search, page, selected, typed, setTyped, update } = useListState(['role', 'organization', 'status', 'sort']);
  const list = useGet<Paged<UserRow>>(`/users?${query({ search, role: values.role, organization: values.organization, status: values.status,
    sort: values.sort, offset: page * 100, limit: 100 })}`);
  const options = useGet<{ roles: { id: number; name: string }[]; organizations: { id: number; name: string }[] }>('/users/options');
  const columns = useMemo(() => [
    col.accessor((u) => display(u), {
      id: 'name', header: 'User · user name', meta: { width: '26%' },
      cell: (c) => <div style={{ minWidth: 0 }}><b>{c.getValue()}</b><div style={subText}>{c.row.original.userName ?? ''}</div></div>,
    }),
    col.accessor((u) => u.role ?? '–', { id: 'role', header: 'Role', meta: { width: '18%' } }),
    col.accessor((u) => u.organization ?? '–', {
      id: 'org', header: 'Organisation · location', meta: { width: '30%' },
      cell: (c) => <div style={{ minWidth: 0 }}>{c.getValue()}<div style={subText}>{c.row.original.location ?? ''}</div></div>,
    }),
    col.accessor('lastLogin', { header: 'Last sign-in', meta: { width: '14%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
    col.accessor((u) => (u.locked ? 'Locked' : u.enabled ? 'Enabled' : 'Disabled'), { id: 'state', header: 'Account', meta: { width: '10%' } }),
  ], []);
  const narrow = useMemo(() => columns.filter((c) => !['role', 'state'].includes(c.id ?? '')), [columns]);
  const pg = pager(list.data?.total ?? 0, page, 100, (p) => update({ page: p ? String(p) : null }));
  return (
    <Page>
      <PageHeader title="Users" description={DESCRIPTION} beside={<AppViews name="Users" />} />
      <FilterBar>
        <TextInput value={typed} onChange={(e) => setTyped(e.currentTarget.value)} placeholder="Name, user name, email or phone" leftSection={<IconSearch size={15} />} w={230}
                   aria-label="Search users" rightSection={typed ? <IconX size={14} style={{ cursor: 'pointer' }} onClick={() => setTyped('')} aria-label="Clear search" /> : null} />
        <Select placeholder="Any role" value={values.role || null} clearable searchable w={170} aria-label="Role"
                data={(options.data?.roles ?? []).map((o) => ({ value: String(o.id), label: o.name }))} onChange={(v) => update({ role: v, page: null })} />
        <Select placeholder="Any organisation" value={values.organization || null} clearable searchable w={200} aria-label="Organisation"
                data={(options.data?.organizations ?? []).map((o) => ({ value: String(o.id), label: o.name }))} onChange={(v) => update({ organization: v, page: null })} />
        <Select placeholder="Any account" value={values.status || null} clearable w={170} aria-label="Account status" data={STATUS} onChange={(v) => update({ status: v, page: null })} />
      </FilterBar>
      <div style={{ flex: 1, minHeight: 0, display: 'flex', gap: 12 }}>
        <DataTable label="Users" isActive={(r) => r.enabled && !r.locked} data={list.data?.rows ?? []} columns={selected !== undefined ? narrow : columns} getRowId={(r) => String(r.id)}
                   loading={list.isLoading} selectedId={selected !== undefined ? String(selected) : undefined} onRowClick={(r) => update({ selected: String(r.id) })}
                   emptyMessage="No users match." footer={list.isError ? `Could not load: ${(list.error as Error).message}` : pg.footer} footerRight={pg.footerRight} />
        {selected !== undefined && <QuickView id={selected} onClose={() => update({ selected: null })} />}
      </div>
    </Page>
  );
}

interface UserRecord { user: UserRow; modified?: string; applications: number }

function QuickView({ id, onClose }: { id: number; onClose: () => void }) {
  const base = useBase();
  const r = useGet<UserRecord>(`/users/${id}`);
  const u = r.data?.user;
  return (
    <Paper withBorder p="md" w={300} style={{ flex: '0 0 300px', overflowY: 'auto' }} aria-label="Quick view">
      {r.isError && <Text c="red">{(r.error as Error).message}</Text>}
      {u && r.data && (
        <Stack gap="sm">
          <Group justify="space-between" align="flex-start" wrap="nowrap">
            <div><Text fw={700} fz={16}>{display(u)}</Text><Text fz={12} c="dimmed">{u.userName}</Text></div>
            <Button variant="subtle" color="gray" size="compact-sm" onClick={onClose} aria-label="Close quick view"><IconX size={16} /></Button>
          </Group>
          <Group gap={6}><AccountChip u={u} /></Group>
          <Text fz={13}><Text span c="dimmed">Role </Text>{u.role ?? '–'}</Text>
          <Text fz={13}><Text span c="dimmed">Organisation </Text>{u.organization ?? '–'}</Text>
          <Text fz={13}><Text span c="dimmed">Applications </Text>{r.data.applications}</Text>
          <Text fz={13}><Text span c="dimmed">Last sign-in </Text>{formatDateTime(u.lastLogin)}</Text>
          <Button component={Link} to={`${base}/${id}`} color="navy.8" fullWidth>Open record</Button>
        </Stack>
      )}
    </Paper>
  );
}

function Record() {
  const base = useBase();
  const id = Number(useParams().id);
  const links = useLinks();
  const r = useGet<UserRecord>(Number.isFinite(id) ? `/users/${id}` : undefined);
  const d = r.data;
  const u = d?.user;
  if (r.isError) return <Page><Text c="dimmed">{(r.error as Error).message}. <Anchor component={Link} to={`${base}/list`}>Back to the list</Anchor></Text></Page>;
  return (
    <Page>
      <RecordHeader backTo={`${base}/list`} backLabel="Users" title={u ? display(u) : 'Loading…'} status={u && <AccountChip u={u} />}
        facts={u && <>{u.userName} · {u.role ?? 'No role'} · <AppLink base={links.organizations} id={u.organizationId}>{u.organization ?? 'No organisation'}</AppLink></>}
        figures={<>
          <Figure label="Applications" value={d ? String(d.applications) : '…'} />
          <Figure label="Sign-ins" value={u ? fmtCount(u.logins) : '…'} />
          <Figure label="Last sign-in" value={u ? formatDate(u.lastLogin) : '…'} />
          <Figure label="Since" value={u ? formatDate(u.created) : '…'} />
        </>} />
      <RecordTabs base={`${base}/${id}`} tabs={[{ path: '', label: 'Details' }, { path: 'applications', label: 'Applications' }, { path: 'sign-ins', label: 'Sign-ins' }]} />
      <Routes>
        <Route index element={u && d ? <DetailList items={[
          ['Name', u.name || '–'], ['User name', u.userName || '–', true], ['Email', u.email || '–'], ['Phone', u.phone || '–', true],
          ['Role', u.role ?? '–'], ['Role type', humanize(u.roleType)], ['Organisation', u.organization ?? '–'],
          ['Location', u.location ? <AppLink base={links.locations} id={u.locationId}>{u.location}</AppLink> : '–'],
          ['Account', u.locked ? 'Locked' : u.enabled ? 'Enabled' : 'Disabled'], ['Expired', u.expired ? 'Yes' : 'No'],
          ['Created', formatDate(u.created)], ['Last changed', formatDate(d.modified)],
        ]} /> : null} />
        <Route path="applications" element={<Applications id={id} />} />
        <Route path="sign-ins" element={<SignIns id={id} />} />
      </Routes>
    </Page>
  );
}

interface Application { id: number; module?: string; application?: string; description?: string; active: boolean; granted?: string }
const appCol = createColumnHelper<Application>();

function Applications({ id }: { id: number }) {
  const q = useGet<Application[]>(`/users/${id}/applications`);
  const columns = useMemo(() => [
    appCol.accessor((a) => (a.module ?? '–').toUpperCase(), { id: 'module', header: 'Module', meta: { width: '14%', mono: true } }),
    appCol.accessor((a) => a.application ?? '–', { id: 'app', header: 'Application', meta: { width: '30%' }, cell: (c) => <b>{c.getValue()}</b> }),
    appCol.accessor((a) => a.description ?? '', { id: 'desc', header: 'Description', meta: { width: '40%' } }),
    appCol.accessor('granted', { header: 'Granted', meta: { width: '14%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
  ], []);
  return <DataTable label="Applications" isActive={(r) => r.active} data={q.data ?? []} columns={columns} getRowId={(a) => String(a.id)} loading={q.isLoading}
                    footer={`${q.data?.length ?? 0} applications · change access in the legacy Users page for now`} emptyMessage="This user has no applications." />;
}

interface SignIn { id: number; in?: string; out?: string; host?: string }
const signCol = createColumnHelper<SignIn>();

function SignIns({ id }: { id: number }) {
  const q = useGet<SignIn[]>(`/users/${id}/sign-ins`);
  const columns = useMemo(() => [
    signCol.accessor('in', { header: 'Signed in', meta: { width: '30%', nowrap: true }, cell: (c) => formatDateTime(c.getValue()) }),
    signCol.accessor('out', { header: 'Signed out', meta: { width: '30%', nowrap: true }, cell: (c) => formatDateTime(c.getValue()) }),
    signCol.accessor((s) => s.host ?? '–', { id: 'host', header: 'From', meta: { width: '38%', mono: true } }),
  ], []);
  return <DataTable label="Sign-ins" data={q.data ?? []} columns={columns} getRowId={(s) => String(s.id)} loading={q.isLoading}
                    footer={`${q.data?.length ?? 0} sign-ins${(q.data?.length ?? 0) >= 200 ? ' (latest 200)' : ''}`} emptyMessage="No sign-ins recorded." />;
}
